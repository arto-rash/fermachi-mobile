// Admin lookup: find a user, a booking or a payment, then read it. Users can
// be edited, suspended or reactivated here; a tractor job's status moved.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../app/routes.dart';
import '../../app/shell.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/json.dart';
import '../../data/models.g.dart';
import '../../widgets/cards.dart';
import '../../widgets/chips.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/ui.dart';
import '../tractor/tractor_order_screen.dart' show tractorLabel;
import 'admin_common.dart';
import 'admin_edit_sheets.dart';
import 'approvals_screen.dart';

class AdminLookupScreen extends StatefulWidget {
  const AdminLookupScreen({super.key, this.tab, this.attention = false});

  /// users | bookings | payments.
  final String? tab;

  /// Bookings only: just the ones the work inbox flagged.
  final bool attention;
  @override
  State<AdminLookupScreen> createState() => _AdminLookupScreenState();
}

class _AdminLookupScreenState extends State<AdminLookupScreen> {
  late String _tab = const ['users', 'bookings', 'payments'].contains(widget.tab) ? widget.tab! : 'users';
  late bool _attention = widget.attention;
  String _q = '';

  @override
  void didUpdateWidget(AdminLookupScreen old) {
    super.didUpdateWidget(old);
    // Arriving again from the inbox's "Problemli sifarişlər".
    if (widget.tab != old.tab || widget.attention != old.attention) {
      setState(() {
        if (widget.tab != null) _tab = widget.tab!;
        _attention = widget.attention;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final l = t.admin.lookup;
    final hint = switch (_tab) { 'bookings' => l.searchBookings, 'payments' => l.searchPayments, _ => l.searchUsers };
    return TabScaffold(
      title: l.title,
      readingWidth: true,
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
          child: Column(children: [
            SegmentedPills<String>(
              value: _tab,
              onChanged: (v) => setState(() {
                _tab = v;
                _attention = false;
              }),
              options: [
                (value: 'users', label: l.users, icon: null),
                (value: 'bookings', label: l.bookings, icon: null),
                (value: 'payments', label: l.payments, icon: null),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            AdminSearchField(key: ValueKey(_tab), hint: hint, onChanged: (v) => setState(() => _q = v)),
            // Bookings: the flagged ones; payments: bank transfers to confirm.
            if (_tab == 'bookings' || _tab == 'payments')
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Row(children: [
                  Pill(t.common.all, active: !_attention, onPressed: () => setState(() => _attention = false)),
                  const SizedBox(width: AppSpacing.sm),
                  Pill(_tab == 'payments' ? l.pendingTransfers : t.admin.inbox.bookings, active: _attention, onPressed: () => setState(() => _attention = true)),
                ]),
              ),
          ]),
        ),
        Expanded(
          child: switch (_tab) {
            'bookings' => _BookingsList(q: _q, attention: _attention),
            'payments' => _PaymentsList(q: _q, pendingBank: _attention),
            _ => _UsersList(q: _q),
          },
        ),
      ]),
    );
  }
}

Widget _noResults(BuildContext context) =>
    SizedBox(height: 320, child: EmptyState(icon: Ionicons.searchOutline, title: context.t.admin.lookup.noResults));

class _UsersList extends StatelessWidget {
  const _UsersList({required this.q});
  final String q;
  @override
  Widget build(BuildContext context) => InfiniteQueryBuilder<User>(
        queryKey: ['admin', 'users', q],
        fetchPage: (page) => AdminApi.usersPage(page, q: q.isEmpty ? null : q),
        builder: (context, s) {
          if (s.loading && s.items.isEmpty) return const LoadingView();
          if (s.error != null && s.items.isEmpty) return ErrorView(message: s.errorMessage, onRetry: s.refetch);
          return adminInfiniteList<User>(
            s,
            (u) => AppCard(
              onPressed: () => context.push(Routes.adminUser(u.id)),
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(children: [
                Avatar(name: u.name, uri: u.avatarUrl),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(u.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
                    MutedText(u.phone ?? u.email ?? '–', maxLines: 1),
                  ]),
                ),
                if (u.isActive == false) AppBadge(context.t.admin.user.suspended, tone: StatusTone.red),
              ]),
            ),
            _noResults(context),
          );
        },
      );
}

class _BookingsList extends StatelessWidget {
  const _BookingsList({required this.q, required this.attention});
  final String q;
  final bool attention;
  @override
  Widget build(BuildContext context) => InfiniteQueryBuilder<Booking>(
        queryKey: ['admin', 'bookings', q, attention],
        fetchPage: (page) => AdminApi.bookingsPage(page, q: q.isEmpty ? null : q, attention: attention),
        builder: (context, s) {
          if (s.loading && s.items.isEmpty) return const LoadingView();
          if (s.error != null && s.items.isEmpty) return ErrorView(message: s.errorMessage, onRetry: s.refetch);
          return adminInfiniteList<Booking>(
            s,
            (b) => AppCard(
              onPressed: () => context.push(Routes.adminBooking(b.id)),
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(b.reference, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground, fontFamily: 'monospace')),
                    MutedText([b.customer?.name, b.listing?.title].whereType<String>().join(' · '), maxLines: 1),
                    const SizedBox(height: 4),
                    Wrap(spacing: 6, runSpacing: 4, children: [
                      StatusBadge(status: b.status),
                      if (b.attentionReason != null) ReasonChip(context.t.admin.attentionBooking[b.attentionReason!] ?? b.attentionReason!),
                    ]),
                  ]),
                ),
                Text(_total(b) == null ? '–' : fmtMoney(_total(b), b.currency),
                    style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
              ]),
            ),
            _noResults(context),
          );
        },
      );
}

class _PaymentsList extends StatelessWidget {
  const _PaymentsList({required this.q, this.pendingBank = false});
  final String q;

  /// Only bank transfers waiting for "Ödəniş alındı".
  final bool pendingBank;
  @override
  Widget build(BuildContext context) => InfiniteQueryBuilder<Payment>(
        queryKey: ['admin', 'payments', q, pendingBank],
        fetchPage: (page) => AdminApi.paymentsPage(page,
            q: q.isEmpty ? null : q, method: pendingBank ? 'bank_transfer' : null, status: pendingBank ? 'pending' : null),
        builder: (context, s) {
          if (s.loading && s.items.isEmpty) return const LoadingView();
          if (s.error != null && s.items.isEmpty) return ErrorView(message: s.errorMessage, onRetry: s.refetch);
          return adminInfiniteList<Payment>(
            s,
            (p) => AppCard(
              onPressed: p.booking == null ? null : () => context.push(Routes.adminBooking(p.booking!.id)),
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.reference, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground, fontFamily: 'monospace')),
                    MutedText([p.payer?.name, p.payee?.name].whereType<String>().join(' → '), maxLines: 1),
                    MutedText([p.booking?.reference, context.t.payMethod.name[p.method] ?? p.method, fmtDateTime(p.createdAt)].whereType<String>().join(' · '), maxLines: 1),
                    // Cash tractor jobs: what the owner owes us.
                    if (p.commissionOwed == true && p.commissionAmount != null)
                      Text('${context.t.admin.booking.commissionOwed}: ${fmtMoney(p.commissionAmount, p.currency)}',
                          style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w600, color: context.c.amber)),
                    if (isPendingBankTransfer(p))
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: AppButton(context.t.admin.booking.received,
                            icon: Ionicons.checkmarkDoneOutline, small: true, onPressed: () => confirmPaymentReceived(context, p)),
                      ),
                  ]),
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(fmtMoney(p.amount, p.currency), style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
                  const SizedBox(height: 4),
                  StatusBadge(status: p.status),
                ]),
              ]),
            ),
            _noResults(context),
          );
        },
      );
}

// ---------------------------------------------------------------- One user

class AdminUserScreen extends StatefulWidget {
  const AdminUserScreen({super.key, required this.id});
  final int id;
  @override
  State<AdminUserScreen> createState() => _AdminUserScreenState();
}

class _AdminUserScreenState extends State<AdminUserScreen> {
  bool _busy = false;

  Future<void> _toggle(User u) async {
    final t = context.t.admin.user;
    final suspend = u.isActive != false;
    final ok = await showConfirm(
      context,
      title: suspend ? t.suspendTitle : t.reactivateTitle,
      message: suspend ? t.suspendBody : null,
      confirmLabel: suspend ? t.suspend : t.reactivate,
      destructive: suspend,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      suspend ? await AdminApi.suspendUser(u.id) : await AdminApi.reactivateUser(u.id);
      queryClient.invalidate(const ['admin']);
    } catch (e) {
      if (mounted) showToast(context, adminErr(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit(User u) async {
    TractorAccount? acc;
    try {
      acc = await AdminApi.tractorAccount(u.id);
    } catch (_) {
      acc = null;
    }
    if (mounted) await showAdminUserEdit(context, u, acc);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final ut = t.admin.user;
    return QueryBuilder<AdminUserDetail>(
      queryKey: ['admin', 'user', widget.id],
      fetch: () => AdminApi.user(widget.id),
      builder: (context, q) {
        final d = q.data;
        if (d == null) {
          return Scaffold(
            appBar: AppBar(),
            body: q.loading ? const LoadingView() : ErrorView(message: adminErr(context, q.error), onRetry: q.refetch),
          );
        }
        final u = d.user;
        int n(String k) => J.int_(d.stats[k]);
        return Scaffold(
          appBar: AppBar(title: Text(u.name, overflow: TextOverflow.ellipsis)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xxl),
            children: [
              AppCard(
                child: Row(children: [
                  Avatar(name: u.name, uri: u.avatarUrl, size: 56),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(u.name, style: context.tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      AppBadge(u.isActive == false ? ut.suspended : ut.active, tone: u.isActive == false ? StatusTone.red : StatusTone.green),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(children: [
                  InfoRow(icon: Ionicons.callOutline, label: ut.phone, value: u.phone ?? '–'),
                  InfoRow(icon: Ionicons.mailOutline, label: ut.email, value: u.email ?? '–'),
                  InfoRow(icon: Ionicons.locationOutline, label: ut.region, value: u.regionLabel ?? u.region ?? '–'),
                  InfoRow(icon: Ionicons.calendarOutline, label: ut.joined, value: fmtDate(u.createdAt)),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(ut.edit, icon: Ionicons.createOutline, variant: ButtonVariant.outline, full: true, onPressed: () => _edit(u)),
                ]),
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(children: [
                  InfoRow(icon: Ionicons.cartOutline, label: ut.ordersPlaced, value: '${n('orders_placed')}'),
                  InfoRow(icon: Ionicons.briefcaseOutline, label: ut.jobsTaken, value: '${n('jobs_taken')}'),
                  InfoRow(icon: Ionicons.walletOutline, label: ut.spent, value: fmtMoney(J.dbl(d.stats['spent']))),
                  InfoRow(icon: Ionicons.cashOutline, label: ut.earned, value: fmtMoney(J.dbl(d.stats['earned']))),
                ]),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                u.isActive == false ? ut.reactivate : ut.suspend,
                icon: u.isActive == false ? Ionicons.refreshOutline : Ionicons.banOutline,
                variant: u.isActive == false ? ButtonVariant.primary : ButtonVariant.outline,
                full: true,
                loading: _busy,
                onPressed: _busy ? null : () => _toggle(u),
              ),
              // The tractor side: owner company, operator licence, strikes, decisions.
              QueryBuilder<TractorAccount>(
                queryKey: ['admin', 'tractor-account', u.id],
                fetch: () => AdminApi.tractorAccount(u.id),
                builder: (context, tq) {
                  final acc = tq.data;
                  if (acc == null || (acc.owner == null && acc.operator == null)) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.lg),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      SectionHeader(context.t.adminTractor.tractorSide),
                      TractorAccountCard(account: acc, linkUser: false, showTractors: false),
                    ]),
                  );
                },
              ),
              // Their machines: the check, the texpasport, a correction.
              if (d.equipment.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(t.adminTractor.tractors),
                for (final e in d.equipment)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Text(tractorLabel(e.name, e.make, e.model, e.horsepower), style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
                        MutedText([e.typeName, if (e.year != null) '${e.year}', ?e.plateNumber].join(' · ')),
                        if (e.typeSlug == 'tractor')
                          TractorReview(
                            equipmentId: e.id,
                            status: e.approvalStatus,
                            reason: e.approvalReason,
                            hasTexpasport: e.hasTexpasport ?? false,
                            hasBack: e.hasTexpasportBack ?? false,
                            isActive: e.isActive,
                            trailing: AppButton(t.equipment.edit,
                                icon: Ionicons.createOutline, variant: ButtonVariant.outline, small: true, onPressed: () => showAdminTractorEdit(context, e)),
                          ),
                      ]),
                    ),
                  ),
              ],
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(ut.recentBookings),
              if (d.recentBookings.isEmpty)
                MutedText(ut.noBookings)
              else
                for (final b in d.recentBookings)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppCard(
                      onPressed: () => context.push(Routes.adminBooking(b.id)),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(children: [
                        Expanded(child: Text(b.reference, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground))),
                        StatusBadge(status: b.status),
                      ]),
                    ),
                  ),
              const SizedBox(height: AppSpacing.lg),
              HistorySection(subjectType: 'user', subjectId: u.id),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------- One booking

/// Mostly read-only. A tractor job's status can be moved by hand (with a
/// note), and a declared bank transfer marked received.
class AdminBookingScreen extends StatelessWidget {
  const AdminBookingScreen({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final bt = t.admin.booking;
    return QueryBuilder<(Booking, List<Payment>)>(
      queryKey: ['admin', 'booking', id],
      fetch: () => AdminApi.booking(id),
      builder: (context, q) {
        final r = q.data;
        if (r == null) {
          return Scaffold(
            appBar: AppBar(title: Text(bt.title)),
            body: q.loading ? const LoadingView() : ErrorView(message: adminErr(context, q.error), onRetry: q.refetch),
          );
        }
        final (b, payments) = r;
        String money(double? v) => v == null ? '–' : fmtMoney(v, b.currency);
        Widget party(String label, User? u) => AppCard(
              onPressed: u == null ? null : () => context.push(Routes.adminUser(u.id)),
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(children: [
                Avatar(name: u?.name, uri: u?.avatarUrl, size: 36),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    MutedText(label),
                    Text(u?.name ?? '–', style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
                  ]),
                ),
                if (u != null) Icon(Ionicons.chevronForward, size: 16, color: context.c.muted),
              ]),
            );
        return Scaffold(
          appBar: AppBar(title: Text(b.reference)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xxl),
            children: [
              Wrap(spacing: 6, runSpacing: 6, children: [
                StatusBadge(status: b.status),
                if (b.stage != null) AppBadge(t.tractorJob.stage[b.stage!] ?? b.stage!, tone: StatusTone.blue),
                if (b.paymentMethod != null) AppBadge(t.payMethod.name[b.paymentMethod!] ?? b.paymentMethod!),
                if (b.attentionReason != null) ReasonChip(t.admin.attentionBooking[b.attentionReason!] ?? b.attentionReason!),
              ]),
              // A tractor job: move it by hand, with a note both sides see.
              if (b.kind == 'tractor_job') ...[
                const SizedBox(height: AppSpacing.md),
                AppButton(bt.changeStatus, icon: Ionicons.swapHorizontal, variant: ButtonVariant.outline, full: true, onPressed: () => showAdminStatusSheet(context, b)),
              ],
              for (final p in payments.where(isPendingBankTransfer)) ...[
                const SizedBox(height: AppSpacing.sm),
                AppButton('${bt.received} · ${fmtMoney(p.amount, p.currency)}',
                    icon: Ionicons.checkmarkDoneOutline, full: true, onPressed: () => confirmPaymentReceived(context, p)),
              ],
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(bt.parties),
              party(bt.customer, b.customer),
              const SizedBox(height: AppSpacing.sm),
              party(bt.provider, b.provider),
              if (b.listing != null) ...[
                const SizedBox(height: AppSpacing.sm),
                AppCard(
                  onPressed: () => context.push(Routes.adminListing(b.listing!.id)),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        MutedText(bt.listing),
                        Text(b.listing!.title, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
                      ]),
                    ),
                    Icon(Ionicons.chevronForward, size: 16, color: context.c.muted),
                  ]),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(bt.details),
              AppCard(
                child: Column(children: [
                  InfoRow(icon: Ionicons.timeOutline, label: bt.requested, value: fmtDateTime(b.requestedAt)),
                  InfoRow(icon: Ionicons.calendarOutline, label: bt.scheduled, value: b.scheduledFor == null ? '–' : fmtDateTime(b.scheduledFor)),
                  InfoRow(
                    icon: Ionicons.cubeOutline,
                    label: bt.quantity,
                    value: b.quantity != null ? '${b.quantity}' : (b.estimatedHectares != null ? '${b.estimatedHectares} ha' : '–'),
                  ),
                  InfoRow(icon: Ionicons.pricetagOutline, label: bt.quoted, value: money(b.quotedPrice)),
                  InfoRow(icon: Ionicons.handLeftOutline, label: bt.agreed, value: money(b.agreedPrice)),
                  InfoRow(icon: Ionicons.cashOutline, label: bt.kFinal, value: money(b.finalPrice)),
                ]),
              ),
              if (b.conversationId != null) ...[
                const SizedBox(height: AppSpacing.md),
                AppButton(bt.openChat,
                    icon: Ionicons.chatbubblesOutline,
                    variant: ButtonVariant.outline,
                    full: true,
                    onPressed: () => context.push(Routes.adminConversation(b.conversationId!))),
              ],
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(bt.payments),
              if (payments.isEmpty)
                MutedText(bt.noPayments)
              else
                for (final p in payments)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(p.reference, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground, fontFamily: 'monospace')),
                            MutedText([t.payMethod.name[p.method] ?? p.method, fmtDateTime(p.createdAt)].join(' · ')),
                            if (p.commissionOwed == true && p.commissionAmount != null)
                              Text('${bt.commissionOwed}: ${fmtMoney(p.commissionAmount, p.currency)}',
                                  style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w600, color: context.c.amber)),
                          ]),
                        ),
                        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text(fmtMoney(p.amount, p.currency), style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
                          const SizedBox(height: 4),
                          StatusBadge(status: p.status),
                        ]),
                      ]),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}

/// What the order is worth so far: final, agreed, the tractor tariff total, or the quote.
double? _total(Booking b) => b.finalPrice ?? b.agreedPrice ?? b.offeredTotal ?? b.quotedPrice;
