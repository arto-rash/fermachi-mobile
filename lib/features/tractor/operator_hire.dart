// OFFERS (disabled) since 21 Oct 2026: the owner who takes a job drives it,
// so nothing reaches these screens (the router sends /tractor/invites home).
// Kept to bring driver invites back.
//
// Hiring the operator for a won tractor job (FLOWS.md "Traktor işi" →
// Operator): the owner picks a nearby approved operator and invites them at a
// pay per hectare; the operator accepts or declines in their Dəvətlər inbox.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/routes.dart';
import '../../core/api/api_error.dart';
import '../../core/auth.dart';
import '../../core/format.dart';
import '../../core/photos.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/photo_header.dart';
import '../../widgets/ui.dart';
import 'tractor_order_screen.dart';

String _err(BuildContext context, Object e) => e is ApiError ? (e.errors?.values.first.first ?? e.message) : context.t.common.error;

void _refresh(int jobId) {
  queryClient.invalidate(Qk.booking(jobId));
  queryClient.invalidate(['tractor-operators', jobId]);
  queryClient.invalidate(const ['tractor-invites']);
  queryClient.invalidate(const ['bookings']);
}

/// Stages in which the job's operator can still change (before the work).
const _open = ['needs_operator', 'awaiting_funding', 'ready'];

/// The operator block on a job: the owner hires, everyone sees who drives,
/// the operator sees their pay and can step off.
class OperatorSection extends ConsumerWidget {
  const OperatorSection({super.key, required this.job, this.bare = false});
  final Booking job;

  /// Inside the next-step card: the hiring buttons only, no card or title.
  final bool bare;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = job;
    if (!_open.contains(b.stage) && b.operator == null) return const SizedBox.shrink();
    if (b.operator == null) {
      return b.myRole == 'provider' ? _Hire(job: b, bare: bare) : AppCard(child: MutedText(context.t.tractorJob.hintWaitOperator));
    }
    return _Assigned(job: b);
  }
}

class _Hire extends ConsumerStatefulWidget {
  const _Hire({required this.job, this.bare = false});
  final Booking job;
  final bool bare;
  @override
  ConsumerState<_Hire> createState() => _HireState();
}

class _HireState extends ConsumerState<_Hire> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() f) async {
    setState(() => _busy = true);
    try {
      await f();
      _refresh(widget.job.id);
    } catch (e) {
      if (mounted) showToast(context, _err(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final j = context.t.tractorJob;
    final user = ref.watch(authProvider).user;
    final canDrive = user?.isOperator == true && user?.operatorStatus == 'approved';
    return QueryBuilder<OperatorCandidates>(
      queryKey: ['tractor-operators', widget.job.id],
      fetch: () => TractorApi.operators(widget.job.id),
      refetchInterval: const Duration(seconds: 30),
      builder: (context, q) {
        final live = q.data?.liveInvite;
        final body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (!widget.bare) ...[
              Text(j.operator, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
              const SizedBox(height: AppSpacing.sm),
            ],
            if (live != null) ...[
              Text(j.invitedOperator(name: live.operator?.name ?? '–', price: trimNum(live.ratePerHa)),
                  style: TextStyle(fontWeight: FontWeight.w600, color: context.c.foreground)),
              MutedText(j.inviteExpires(time: fmtDateTime(live.expiresAt))),
              const SizedBox(height: AppSpacing.sm),
              AppButton(j.cancelInvite, small: true, variant: ButtonVariant.outline, loading: _busy,
                  onPressed: _busy ? null : () => _run(() => TractorApi.cancelInvite(live.id))),
            ] else ...[
              AppButton(j.findOperator, icon: Ionicons.searchOutline, full: true,
                  onPressed: q.data == null ? null : () => _pick(context, q.data!)),
              if (canDrive) ...[
                const SizedBox(height: AppSpacing.sm),
                AppButton(j.driveMyself, icon: Ionicons.person, variant: ButtonVariant.outline, full: true, loading: _busy,
                    onPressed: _busy ? null : () => _run(() => TractorApi.invite(widget.job.id, user!.id, null))),
              ],
            ],
          ]);
        return widget.bare ? body : AppCard(child: body);
      },
    );
  }

  Future<void> _pick(BuildContext context, OperatorCandidates c) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (ctx) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
          child: _Picker(job: widget.job, candidates: c),
        ),
      );
}

/// The operators the owner can invite, then the pay for the one picked.
class _Picker extends StatefulWidget {
  const _Picker({required this.job, required this.candidates});
  final Booking job;
  final OperatorCandidates candidates;
  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  // The only candidate is picked already: one tap to invite.
  late OperatorCandidate? _picked = widget.candidates.operators.length == 1 ? widget.candidates.operators.single : null;
  late final _rate = TextEditingController(text: widget.candidates.suggestedRate == null ? '' : trimNum(widget.candidates.suggestedRate!));
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _rate.dispose();
    super.dispose();
  }

  double? get _rateValue => double.tryParse(_rate.text.trim().replaceAll(',', '.'));

  /// Below what this operator asks, or below the usual pay for the work.
  String? _payWarning(BuildContext context) {
    final j = context.t.tractorJob;
    final rate = _rateValue, min = _picked?.minRatePerHa, usual = widget.candidates.suggestedRate;
    if (rate == null || _picked == null) return null;
    if (min != null && rate < min) return j.payBelowMin(name: _picked!.name, price: trimNum(min));
    if (usual != null && rate < usual) return j.payLow(price: trimNum(usual));
    return null;
  }

  Future<void> _send() async {
    final rate = _rateValue;
    if (_picked == null || rate == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await TractorApi.invite(widget.job.id, _picked!.id, rate);
      _refresh(widget.job.id);
      if (!mounted) return;
      Navigator.of(context).pop();
      showToast(context, context.t.tractorJob.inviteSent);
    } catch (e) {
      if (mounted) setState(() => _error = _err(context, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final j = t.tractorJob;
    final ops = widget.candidates.operators;
    final ha = widget.job.estimatedHectares ?? 0;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(j.inviteTitle, style: context.tt.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: AppSpacing.md),
        if (ops.isEmpty) MutedText(j.operatorsEmpty),
        for (final o in ops)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppCard(
              onPressed: () => setState(() => _picked = o),
              color: _picked?.id == o.id ? context.c.primarySoft : null,
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(children: [
                Avatar(name: o.name, uri: o.avatarUrl, size: 40),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(o.name, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
                    if (o.ratingCount > 0) Stars(value: o.ratingAvg, count: o.ratingCount, size: 12),
                    MutedText([
                      if (o.experienceYears != null) j.experienceYears(n: o.experienceYears!),
                      j.distance(km: trimNum(o.distanceKm)),
                      if (o.minRatePerHa != null) j.minRate(price: trimNum(o.minRatePerHa!)),
                    ].join(' · ')),
                  ]),
                ),
                if (_picked?.id == o.id) Icon(Ionicons.checkmarkCircle, color: context.c.primary),
              ]),
            ),
          ),
        if (_picked != null) ...[
          const SizedBox(height: AppSpacing.sm),
          AppField(
            label: j.operatorPayPerHa,
            controller: _rate,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
          ),
          if (widget.candidates.suggestedRate != null) MutedText(j.suggestedPay(price: trimNum(widget.candidates.suggestedRate!))),
          if (_rateValue != null) MutedText(j.payTotal(total: trimNum((_rateValue! * ha * 100).roundToDouble() / 100))),
          // A heads-up, never a block: the owner decides the pay.
          if (_payWarning(context) case final w?) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(color: context.c.amberSoft, borderRadius: BorderRadius.circular(AppRadius.md)),
              child: Text(w, style: TextStyle(color: context.c.amber, fontSize: AppFont.sm)),
            ),
          ],
        ],
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(_error!, style: TextStyle(color: context.c.danger, fontSize: AppFont.sm)),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppButton(j.sendInvite, icon: Ionicons.paperPlane, full: true, loading: _saving,
            onPressed: _saving || _picked == null || _rateValue == null ? null : _send),
      ]),
    );
  }
}

/// Who drives: name, rating, phone when it's shared; pay for the owner and
/// the operator; the operator can step off before the work.
class _Assigned extends StatefulWidget {
  const _Assigned({required this.job});
  final Booking job;
  @override
  State<_Assigned> createState() => _AssignedState();
}

class _AssignedState extends State<_Assigned> {
  bool _busy = false;

  Future<void> _withdraw() async {
    final j = context.t.tractorJob;
    final ok = await showConfirm(context, title: j.withdrawOperatorTitle, message: j.withdrawOperatorBody, confirmLabel: j.withdrawOperator, destructive: true);
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      await TractorApi.withdrawAsOperator(widget.job.id);
      _refresh(widget.job.id);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) showToast(context, _err(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final j = context.t.tractorJob;
    final b = widget.job;
    final op = b.operator!;
    final mine = b.myRole == 'operator';
    // Never a card for myself: the driver, or the owner who drives.
    final self = mine || (b.myRole == 'provider' && op.id == b.provider?.id);
    // Once the work is done the bill shows the pay: say it once.
    final settled = const ['awaiting_confirmation', 'completed'].contains(b.stage);
    final pay = !settled && b.myRole != 'customer' && (b.operatorRatePerHa ?? 0) > 0
        ? InfoRow(
            icon: Ionicons.wallet,
            label: mine ? j.yourPay : j.operatorPay,
            value: '${fmtMoney(b.operatorPay)} · ${j.perHa(price: trimNum(b.operatorRatePerHa!))}',
          )
        : null;
    final stepOff = mine && _open.contains(b.stage)
        ? AppButton(j.withdrawOperator, small: true, variant: ButtonVariant.outline, loading: _busy, onPressed: _busy ? null : _withdraw)
        : null;
    if (self) {
      if (pay == null && stepOff == null) return const SizedBox.shrink();
      return AppCard(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ?pay,
          if (pay != null && stepOff != null) const SizedBox(height: AppSpacing.sm),
          ?stepOff,
        ]),
      );
    }
    final phone = op.phone;
    final k = context.c;
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Avatar(name: op.name, uri: op.avatarUrl, size: 52),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(j.operator, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: k.muted)),
              Text(
                [op.name, if ((op.ratingCount ?? 0) > 0) '★ ${op.ratingAvg.toStringAsFixed(1)}'].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: k.foreground),
              ),
            ]),
          ),
          if (phone != null && phone.isNotEmpty) ...[
            AppIconButton(Ionicons.callOutline, label: j.call,
                onPressed: () => unawaited(launchUrl(Uri.parse('tel:${phone.replaceAll(RegExp(r'[^0-9+]'), '')}')))),
            const SizedBox(width: 8),
          ],
          // The job's chat. On olive the icon is light (tone primary), never ink.
          if (b.conversationId != null)
            AppIconButton(Ionicons.chatbubbleOutline, label: context.t.booking.message, tone: IconTone.primary,
                onPressed: () => context.push(Routes.conversation(b.conversationId!))),
        ]),
        if ((phone == null || phone.isEmpty) && b.myRole == 'customer' && b.stage != 'cancelled') ...[
          const SizedBox(height: AppSpacing.xs),
          MutedText(j.phoneAfterFunding),
        ],
        if (pay != null) ...[const SizedBox(height: AppSpacing.sm), pay],
      ]),
    );
  }
}

// ---------------------------------------------------------------- Invites (operator)

class InvitesScreen extends ConsumerWidget {
  const InvitesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final j = t.tractorJob;
    final user = ref.watch(authProvider).user;
    final approved = user?.isOperator == true && user?.operatorStatus == 'approved';
    if (!approved) {
      return Scaffold(
        appBar: AppBar(title: Text(j.invitesTitle)),
        body: EmptyState(icon: Ionicons.timeOutline, title: j.notApprovedOperator,
            action: AppButton(t.accountTypes.complete, variant: ButtonVariant.outline, onPressed: () => context.push(Routes.operatorSetup))),
      );
    }
    return QueryBuilder<List<OperatorInvite>>(
      queryKey: const ['tractor-invites'],
      fetch: TractorApi.invites,
      refetchInterval: const Duration(seconds: 30),
      builder: (context, q) {
        final items = q.data ?? const <OperatorInvite>[];
        final live = items.where((i) => i.status == 'pending').toList();
        // One invite waiting: it gets the whole screen, like an offer letter.
        if (live.length == 1) return _InviteHero(invite: live.single, onRefresh: q.refetch);
        return Scaffold(
          appBar: AppBar(title: Text(j.invitesTitle)),
          body: q.loading && q.data == null
              ? const LoadingView()
              : RefreshIndicator(
                  onRefresh: q.refetch,
                  child: items.isEmpty
                      ? ListView(children: [SizedBox(height: 320, child: EmptyState(icon: Ionicons.mailOpenOutline, title: j.invitesEmpty))])
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (_, i) => InviteCard(invite: items[i]),
                        ),
                ),
        );
      },
    );
  }
}

/// Answers an invite; on yes, opens the job. Returns when done.
Future<void> _respond(BuildContext context, OperatorInvite i, String action) async {
  try {
    if (action == 'accept') {
      await TractorApi.acceptInvite(i.id);
    } else {
      await TractorApi.declineInvite(i.id);
    }
    _refresh(i.bookingId);
    if (!context.mounted) return;
    if (action == 'accept') {
      showToast(context, context.t.tractorJob.inviteAccepted);
      unawaited(context.push(Routes.booking(i.bookingId)));
    }
  } catch (e) {
    if (context.mounted) showToast(context, _err(context, e));
  }
}

/// Hours until the invite lapses (at least 1), or null when there's no deadline.
int? _hoursLeft(OperatorInvite i) {
  final at = parseIso(i.expiresAt);
  if (at == null) return null;
  final h = at.difference(DateTime.now()).inMinutes / 60;
  return h <= 1 ? 1 : h.floor();
}

/// One invite, full screen: the cab photo, who calls and for what, the pay,
/// the details, and yes / no at the bottom.
class _InviteHero extends StatefulWidget {
  const _InviteHero({required this.invite, required this.onRefresh});
  final OperatorInvite invite;
  final Future<void> Function() onRefresh;
  @override
  State<_InviteHero> createState() => _InviteHeroState();
}

class _InviteHeroState extends State<_InviteHero> {
  String? _busy;

  Future<void> _go(String action) async {
    setState(() => _busy = action);
    await _respond(context, widget.invite, action);
    if (mounted) setState(() => _busy = null);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final j = t.tractorJob;
    final k = context.c;
    final i = widget.invite;
    final job = i.job;
    final tr = job.tractor;
    final hours = _hoursLeft(i);
    final work = categoryName(job.category?.name, job.category?.slug);
    Widget row(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [
            Text(label, style: TextStyle(fontSize: 14, color: k.muted)),
            const SizedBox(width: 12),
            Expanded(child: Text(value, textAlign: TextAlign.end, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: k.foreground))),
          ]),
        );
    final details = <(String, String)>[
      if (tr != null) (j.tractor, tractorLabel(tr.name, tr.make, tr.model, tr.horsepower)),
      (j.area, [if ((job.place ?? '').isNotEmpty) job.place!, if (i.distanceKm != null) j.distance(km: trimNum(i.distanceKm!))].join(' · ')),
      if (i.owner != null) (j.owner, [i.owner!.name, if (i.owner!.ratingCount > 0) '★ ${i.owner!.ratingAvg.toStringAsFixed(1)}'].join(' · ')),
    ].where((d) => d.$2.isNotEmpty).toList();
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: widget.onRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: PhotoHeader(
            asset: Photos.cab,
            alignment: const Alignment(0, -0.4),
            height: 380,
            leading: AppIconButton(Ionicons.close, label: t.common.close, tone: IconTone.glass,
                onPressed: () => context.canPop() ? context.pop() : context.go(Routes.bookings)),
            trailing: hours == null ? null : Tag(j.hoursLeft(n: hours), tone: TagTone.glass, icon: Ionicons.timeOutline),
            eyebrow: i.owner == null ? null : j.invitedBy(name: i.owner!.name),
            title: '$work, ${trimNum(job.hectares)} ${t.common.ha}',
            subtitle: [dateRange(job.startDate, job.endDate), if ((job.place ?? '').isNotEmpty) job.place!].join(' · '),
            sheet: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg + 2, 0, AppSpacing.lg + 2, AppSpacing.xl),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                AppCard(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(j.earnings, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: k.muted)),
                        Text(fmtMoney(i.totalPay), style: displayStyle(size: 44, color: k.foreground, height: 1)),
                        const SizedBox(height: 4),
                        Text('${j.perHa(price: trimNum(i.ratePerHa))} × ${trimNum(job.hectares)} ${t.common.ha}',
                            style: TextStyle(fontSize: 13, color: k.muted)),
                      ]),
                    ),
                    Tag(j.moneySafe, tone: TagTone.ok, icon: Ionicons.shieldCheckmarkOutline),
                  ]),
                ),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(children: [
                      for (final (n, d) in details.indexed) ...[
                        if (n > 0) Divider(height: 1, color: k.border),
                        row(d.$1, d.$2),
                      ],
                    ]),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Ionicons.callOutline, size: 16, color: k.muted),
                  const SizedBox(width: 8),
                  Expanded(child: Text(j.phonePrivate, style: TextStyle(fontSize: 13, color: k.subtle))),
                ]),
              ]),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(22, 14, 22, 14 + MediaQuery.paddingOf(context).bottom),
        decoration: BoxDecoration(color: k.card, border: Border(top: BorderSide(color: k.border))),
        child: Row(children: [
          Expanded(
            flex: 5,
            child: AppButton(j.decline, variant: ButtonVariant.outline, large: true, full: true, loading: _busy == 'decline',
                onPressed: _busy != null ? null : () => _go('decline')),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 8,
            child: AppButton(j.accept, large: true, full: true, loading: _busy == 'accept',
                onPressed: _busy != null ? null : () => _go('accept')),
          ),
        ]),
      ),
    );
  }
}

/// One invite: the work, the pay, the days, and yes / no while it's live.
class InviteCard extends StatefulWidget {
  const InviteCard({super.key, required this.invite});
  final OperatorInvite invite;
  @override
  State<InviteCard> createState() => _InviteCardState();
}

class _InviteCardState extends State<InviteCard> {
  String? _busy;

  Future<void> _go(String action) async {
    setState(() => _busy = action);
    await _respond(context, widget.invite, action);
    if (mounted) setState(() => _busy = null);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final j = t.tractorJob;
    final k = context.c;
    final i = widget.invite;
    final job = i.job;
    final live = i.status == 'pending';
    final hours = live ? _hoursLeft(i) : null;
    return AppCard(
      onPressed: i.status == 'accepted' ? () => context.push(Routes.booking(i.bookingId)) : null,
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(Photos.cab, width: 64, height: 64, fit: BoxFit.cover, cacheWidth: 192),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${categoryName(job.category?.name, job.category?.slug)}, ${trimNum(job.hectares)} ${t.common.ha}',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: k.foreground)),
              const SizedBox(height: 2),
              Text(
                [dateRange(job.startDate, job.endDate), if (i.distanceKm != null) j.distance(km: trimNum(i.distanceKm!)), ?i.owner?.name].join(' · '),
                style: TextStyle(fontSize: 12, color: k.muted),
              ),
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 4, children: [
                Tag(fmtMoney(i.totalPay), tone: TagTone.ok, icon: Ionicons.walletOutline),
                if (hours != null) Tag(j.hoursLeft(n: hours), tone: TagTone.warn, icon: Ionicons.timeOutline)
                else if (!live) Tag(j.inviteStatus[i.status] ?? i.status, tone: i.status == 'accepted' ? TagTone.ok : TagTone.neutral),
              ]),
            ]),
          ),
        ]),
        if (live) ...[
          const SizedBox(height: AppSpacing.md),
          Row(children: [
            Expanded(
              child: AppButton(j.decline, variant: ButtonVariant.outline, full: true, loading: _busy == 'decline',
                  onPressed: _busy != null ? null : () => _go('decline')),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: AppButton(j.accept, icon: Ionicons.checkmark, full: true, loading: _busy == 'accept',
                  onPressed: _busy != null ? null : () => _go('accept')),
            ),
          ]),
        ],
      ]),
    );
  }
}
