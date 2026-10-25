// Booking / order detail: status banner,
// "what to do next", price negotiation, escrow, details, counterparty,
// timeline, and the action panels. Client rules only MIRROR the server's
// state machine (FLOWS.md) to hide actions it would reject.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/api_error.dart';
import '../../core/auth.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/i18n/strings.g.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../tractor/payment_methods.dart';
import '../tractor/tractor_job_screens.dart';
import '../../widgets/cards.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/ui.dart';
import '../../widgets/map_picker.dart';
import '../../widgets/when_picker.dart';
import '../../widgets/delights/celebrate.dart';
import '../../app/routes.dart';

enum _Panel { accept, complete, review, pay, cancel, propose, withdraw }

String _n(num n) => n == n.roundToDouble() ? n.round().toString() : n.toString();
double? _parse(String s) => double.tryParse(s.replaceAll(',', '.'));
bool _past(String? iso) => (DateTime.tryParse(iso ?? '')?.isBefore(DateTime.now())) ?? false;

class BookingDetailScreen extends ConsumerStatefulWidget {
  const BookingDetailScreen({super.key, required this.id});
  final int id;
  @override
  ConsumerState<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends ConsumerState<BookingDetailScreen> {
  bool _starting = false, _agreeing = false;

  void _refresh() {
    queryClient.invalidate(Qk.booking(widget.id));
    queryClient.invalidate(const ['bookings']);
  }

  Future<void> _run(Future<void> Function() f, String failTitle) async {
    try {
      await f();
      _refresh();
    } catch (e) {
      if (mounted) unawaited(showAlert(context, failTitle, e is ApiError ? e.message : context.t.common.error));
    }
  }

  Future<void> _open(_Panel p, Booking b) => _panelSheet(
        context,
                switch (p) {
                  _Panel.accept => _AcceptPanel(booking: b, onDone: _refresh),
                  _Panel.propose => _ProposePanel(booking: b, onDone: _refresh),
                  _Panel.withdraw => _WithdrawPanel(booking: b, onDone: _refresh),
                  _Panel.complete => _CompletePanel(booking: b, onDone: _refresh),
                  _Panel.review => _ReviewPanel(booking: b, onDone: _refresh),
                  _Panel.pay => _PayPanel(booking: b, onDone: _refresh),
                  _Panel.cancel => _CancelPanel(booking: b, onDone: _refresh, meId: ref.read(authProvider).user?.id),
                },
      );

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final me = ref.watch(authProvider).user?.id;
    return QueryBuilder<Booking>(
      queryKey: Qk.booking(widget.id),
      fetch: () => BookingApi.get(widget.id),
      builder: (context, q) {
        final b = q.data;
        if (q.loading) {
          return Scaffold(
            appBar: AppBar(title: Text(t.nav.booking)),
            body: const LoadingView(),
          );
        }
        if (b == null) {
          return Scaffold(
            appBar: AppBar(title: Text(t.nav.booking)),
            body: Padding(padding: const EdgeInsets.all(AppSpacing.xl), child: BodyText(t.booking.couldNotLoad)),
          );
        }
        if (b.kind == 'tractor_job') return TractorJobScreen(booking: b);
        return QueryBuilder<List<Conversation>>(
          queryKey: Qk.conversations,
          fetch: MessagingApi.conversations,
          builder: (context, cq) => _body(context, b, me, cq.data),
        );
      },
    );
  }

  Widget _body(BuildContext context, Booking b, int? me, List<Conversation>? convos) {
    final t = context.t;
    // The chat thread is created on accept; prefer the booking's own id.
    final convoId = b.conversationId ?? convos?.where((c) => c.bookingId == b.id).firstOrNull?.id;
    final isOrder = b.kind == 'order';
    final isCustomer = me != null && me == b.customer?.id;
    final isProvider = me != null && me == b.provider?.id;
    final counterparty = isProvider ? b.customer : b.provider;
    final terminal = const ['completed', 'cancelled', 'declined'].contains(b.status);
    final price = b.finalPrice ?? b.agreedPrice ?? b.quotedPrice;
    final agreed = b.agreedPrice != null;
    final expired = b.isExpired ?? false;
    final negotiable = b.provider != null && !expired && const ['pending', 'accepted', 'scheduled'].contains(b.status);
    final proposedByMe = b.priceProposedBy != null && b.priceProposedBy == me;
    // Jobs may start at most 2h before their scheduled time (server-enforced).
    final sched = DateTime.tryParse(b.scheduledFor ?? '');
    final startWindowOpen = sched == null || DateTime.now().isAfter(sched.subtract(const Duration(hours: 2)));
    final canCancel = !terminal && b.status != 'in_progress';
    final owesCancelFee = b.status == 'cancelled' && (b.cancellationFee ?? 0) > 0 && !(b.isPaid ?? false);
    final funded = b.isFunded ?? false;
    final providerDone = b.providerDoneAt != null;
    final customerDone = b.customerDoneAt != null;
    final inEscrow = funded && !(b.isPaid ?? false) && !terminal;
    final canFund = isCustomer && agreed && !funded && !terminal && const ['accepted', 'scheduled', 'in_progress'].contains(b.status);
    final canConfirmDone =
        isCustomer &&
        funded &&
        providerDone &&
        !customerDone &&
        !terminal &&
        (isOrder ? (b.status == 'accepted' || b.status == 'scheduled') : b.status == 'in_progress');

    String? nextStep;
    if (!terminal) {
      if (isCustomer) {
        if (b.status == 'pending') {
          nextStep = t.booking.nextWaitingAccept;
        } else if (!agreed) {
          nextStep = t.booking.nextAgreePrice;
        } else if (canFund) {
          nextStep = t.booking.nextFund;
        } else if (canConfirmDone) {
          nextStep = t.booking.nextConfirm;
        } else if (inEscrow) {
          nextStep = t.booking.nextWaitingWork;
        }
      } else if (isProvider) {
        if (b.status == 'pending') {
          nextStep = t.booking.nextReviewRequest;
        } else if (!agreed) {
          nextStep = t.booking.nextAgreePrice;
        } else if (!funded) {
          nextStep = t.booking.nextWaitingPayment;
        } else if (providerDone && !customerDone) {
          nextStep = t.booking.nextWaitingCustomerConfirm;
        } else {
          nextStep = t.booking.nextDoWork;
        }
      }
    }

    final actions = <({String id, String label, IconData icon, ButtonVariant variant, VoidCallback onTap})>[];
    void add(String id, String label, IconData icon, VoidCallback onTap, [ButtonVariant v = ButtonVariant.primary]) =>
        actions.add((id: id, label: label, icon: icon, variant: v, onTap: onTap));

    if (isCustomer) {
      if (canCancel) {
        add(
          'cancel',
          isOrder ? t.booking.cancelOrder : t.booking.cancelRequest,
          Ionicons.closeCircleOutline,
          () => _open(_Panel.cancel, b),
          ButtonVariant.danger,
        );
      }
      if (owesCancelFee) add('pay', t.booking.payCancellationFee, Ionicons.cardOutline, () => _open(_Panel.pay, b));
      if (canFund) add('pay', t.booking.payIntoEscrow, Ionicons.lockClosedOutline, () => _open(_Panel.pay, b));
      if (canConfirmDone) {
        add('confirmDone', t.booking.confirmDone, Ionicons.checkmarkDoneOutline, () async {
          if (await showConfirm(context, title: t.booking.confirmDone, message: t.booking.confirmDoneBody, confirmLabel: t.booking.confirmDoneCta)) {
            unawaited(_run(() => BookingApi.confirmDone(b.id), t.booking.couldNotConfirm));
          }
        });
      }
      if (b.status == 'completed' && !(b.hasMyReview ?? false)) {
        add('review', t.booking.leaveReview, Ionicons.starOutline, () => _open(_Panel.review, b), ButtonVariant.outline);
      }
    }
    if (isProvider && !isCustomer) {
      if (b.status == 'pending' && !expired) add('accept', t.booking.accept, Ionicons.checkmarkCircleOutline, () => _open(_Panel.accept, b));
      if (b.status == 'pending') add('decline', t.booking.decline, Ionicons.closeCircleOutline, () => _open(_Panel.cancel, b), ButtonVariant.danger);
      // A job starts only once agreed, funded, and near its scheduled time.
      if (!isOrder && agreed && funded && startWindowOpen && (b.status == 'accepted' || b.status == 'scheduled')) {
        add('start', t.booking.startJob, Ionicons.playCircleOutline, () async {
          setState(() => _starting = true);
          await _run(() => BookingApi.start(b.id), t.booking.couldNotStart);
          if (mounted) setState(() => _starting = false);
        });
      }
      if (!providerDone && funded && agreed && (b.status == 'in_progress' || (isOrder && (b.status == 'accepted' || b.status == 'scheduled')))) {
        add('complete', t.booking.markDone, Ionicons.checkmarkDoneOutline, () => _open(_Panel.complete, b));
      }
      if ((isOrder && b.status == 'accepted') || (!isOrder && (b.status == 'accepted' || b.status == 'scheduled'))) {
        add('withdraw', t.booking.withdraw, Ionicons.exitOutline, () => _open(_Panel.withdraw, b), ButtonVariant.danger);
      }
      if (b.status == 'completed' && !(b.hasMyReview ?? false)) {
        add('review', t.booking.leaveReview, Ionicons.starOutline, () => _open(_Panel.review, b), ButtonVariant.outline);
      }
    }
    final showStartWindowHint = isProvider && !isOrder && agreed && !startWindowOpen && (b.status == 'accepted' || b.status == 'scheduled');

    final tone = expired ? StatusTone.red : statusTone(b.status);
    final cat = categoryName(b.category?.name, b.category?.slug);
    final headerTitle = b.listing?.title ?? (cat.isNotEmpty ? cat : (isOrder ? t.booking.order : t.booking.booking));
    const gap = SizedBox(height: AppSpacing.md);
    final bottom = MediaQuery.paddingOf(context).bottom;

    Widget chip(IconData icon, String label, Color bg, Color fg) => Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: AppFont.xs, fontWeight: FontWeight.w700, color: fg),
          ),
        ],
      ),
    );

    String priceCaption() {
      if (b.finalPrice != null) return t.booking.finalPrice;
      if (agreed) return t.booking.agreedPrice;
      if (b.quotedPrice != null) {
        if (b.priceProposedBy == null) return t.booking.quotedPrice;
        return proposedByMe ? t.booking.yourProposal : t.booking.theirProposal;
      }
      return t.booking.priceAgreement;
    }

    Widget noteBlock(String label, String text, {Color? color}) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MutedText(label),
          const SizedBox(height: 2),
          BodyText(text, style: color != null ? TextStyle(color: color) : null),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text('#${b.reference}')),
      body: Stack(
        children: [
          RefreshIndicator(
            color: context.c.primary,
            onRefresh: () async => _refresh(),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                actions.isNotEmpty ? 90.0 + 56 * actions.length : bottom + AppSpacing.xl,
              ),
              children: [
                // Status banner.
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(color: tone.bgOf(context), borderRadius: BorderRadius.circular(AppRadius.lg)),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(color: context.c.card.withValues(alpha: 0.6), shape: BoxShape.circle),
                        child: Icon(_statusIcon(b.status), size: 24, color: tone.fgOf(context)),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              expired ? t.booking.expired : _statusHeadline(b, t),
                              style: TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w800, color: tone.fgOf(context)),
                            ),
                            Text(
                              expired ? t.booking.expiredHint : headerTitle,
                              style: TextStyle(fontSize: AppFont.sm, color: tone.fgOf(context).withValues(alpha: 0.85)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // A won lot settles as an ordinary order with the auction's deadline.
                if (b.auctionId != null) ...[
                  gap,
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: context.c.card,
                      border: Border.all(color: context.c.border),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.gavel_outlined, size: 18, color: context.c.primary),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.auction.orderFromAuction,
                                style: const TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700),
                              ),
                              if (b.auctionPaymentDueAt != null && !funded)
                                Text(
                                  t.auction.payBy(date: fmtDateTime(b.auctionPaymentDueAt)),
                                  style: TextStyle(fontSize: AppFont.xs, color: context.c.muted),
                                ),
                            ],
                          ),
                        ),
                        // HƏRRAC (disabled): if (b.auctionId case final auctionId?) TextLink(t.auction.lot, onPressed: () => context.push(Routes.auction(auctionId))),
                      ],
                    ),
                  ),
                ],
                if (nextStep != null && !expired) ...[
                  gap,
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.lg),
                    decoration: BoxDecoration(color: context.c.primarySoft, borderRadius: BorderRadius.circular(AppRadius.lg)),
                    child: Row(
                      children: [
                        Icon(Ionicons.chevronForwardCircle, size: 20, color: context.c.primary),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            nextStep,
                            style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w600, color: context.c.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (price != null || negotiable) ...[
                  gap,
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  MutedText(priceCaption()),
                                  if (price != null)
                                    Text(
                                      fmtMoney(price, b.currency),
                                      style: TextStyle(fontSize: AppFont.xxl, fontWeight: FontWeight.w800, color: context.c.primary),
                                    )
                                  else
                                    Text(
                                      t.booking.noPriceYet,
                                      style: TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w700, color: context.c.muted),
                                    ),
                                  if (isCustomer && (b.buyerFee ?? 0) > 0 && b.status != 'cancelled')
                                    MutedText(
                                      '${t.booking.serviceFee(rate: ((b.buyerCommissionRate ?? 0) * 100).round())}: ${fmtMoney(b.buyerFee, b.currency)}',
                                    ),
                                  if (b.totalDue != null && price != null && b.totalDue != price && b.status != 'cancelled')
                                    MutedText('${t.booking.totalDue}: ${fmtMoney(b.totalDue, b.currency)}'),
                                ],
                              ),
                            ),
                            Icon(
                              b.finalPrice != null || agreed ? Ionicons.checkmarkCircle : Ionicons.cashOutline,
                              size: 30,
                              color: b.finalPrice != null || agreed ? context.c.green : context.c.primary,
                            ),
                          ],
                        ),
                        if (agreed && b.finalPrice == null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          MutedText('${t.booking.priceAgreedOn}${b.priceAgreedAt != null ? ' · ${fmtDateTime(b.priceAgreedAt)}' : ''}'),
                        ],
                        // Provider sees their take-home after commission.
                        if (isProvider && b.providerNet != null && (b.cancellationFee ?? 0) == 0) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Container(
                            padding: const EdgeInsets.only(top: AppSpacing.sm),
                            decoration: BoxDecoration(
                              border: Border(top: BorderSide(color: context.c.border)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: MutedText(t.booking.youReceive)),
                                    Text(
                                      fmtMoney(b.providerNet, b.currency),
                                      style: TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w800, color: context.c.green),
                                    ),
                                  ],
                                ),
                                MutedText(
                                  t.booking.commissionNote(rate: ((b.commissionRate ?? 0.2) * 100).round()),
                                  style: const TextStyle(fontSize: AppFont.xs),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (inEscrow || (b.isPaid ?? false) || ((b.hasMyReview ?? false) && b.status == 'completed')) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              if (inEscrow) chip(Ionicons.lockClosed, t.booking.inEscrow, context.c.accentSoft, context.c.amber),
                              if (b.isPaid ?? false) chip(Ionicons.checkmarkCircle, t.booking.released, context.c.greenSoft, context.c.green),
                              if ((b.hasMyReview ?? false) && b.status == 'completed')
                                chip(Ionicons.star, t.booking.reviewed, context.c.accentSoft, context.c.amber),
                            ],
                          ),
                        ],
                        if (b.proposedScheduledFor != null && b.finalPrice == null && negotiable) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              Icon(Ionicons.calendarOutline, size: 15, color: context.c.amber),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '${t.booking.proposedNewTime}: ${fmtDateTime(b.proposedScheduledFor)}',
                                  style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: context.c.amber),
                                ),
                              ),
                            ],
                          ),
                        ],
                        // Agree / counter until both sides lock the price.
                        if (!agreed && b.finalPrice == null && negotiable && (isCustomer || isProvider)) ...[
                          if (proposedByMe) ...[const SizedBox(height: AppSpacing.sm), MutedText(t.booking.waitingForTheirAgreement)],
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              if (!proposedByMe && b.quotedPrice != null && b.priceProposedBy != null) ...[
                                Expanded(
                                  child: AppButton(
                                    t.booking.agreeToPrice,
                                    icon: Ionicons.checkmark,
                                    loading: _agreeing,
                                    onPressed: () async {
                                      setState(() => _agreeing = true);
                                      await _run(() => BookingApi.agreePrice(b.id), t.booking.couldNotAgree);
                                      if (mounted) setState(() => _agreeing = false);
                                    },
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                              ],
                              Expanded(
                                child: AppButton(
                                  b.quotedPrice != null ? t.booking.counterOffer : t.booking.proposePrice,
                                  icon: Ionicons.swapHorizontal,
                                  variant: ButtonVariant.outline,
                                  onPressed: () => _open(_Panel.propose, b),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          MutedText(t.booking.negotiationExplainer, style: const TextStyle(fontSize: AppFont.xs)),
                        ],
                      ],
                    ),
                  ),
                ],
                gap,
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(isOrder ? t.booking.orderDetails : t.booking.jobDetails),
                      if (b.category != null)
                        InfoRow(icon: Ionicons.appsOutline, label: t.booking.category, value: categoryName(b.category!.name, b.category!.slug)),
                      if (b.quantity != null) InfoRow(icon: Ionicons.cubeOutline, label: t.booking.quantity, value: _n(b.quantity!)),
                      if (b.unitPrice != null) InfoRow(icon: Ionicons.pricetagOutline, label: t.booking.unitPrice, value: fmtMoney(b.unitPrice, b.currency)),
                      if (b.farm != null) InfoRow(icon: Ionicons.mapOutline, label: t.booking.farm, value: b.farm!.name),
                      if (b.farm?.sizeHectares != null)
                        InfoRow(icon: Ionicons.expandOutline, label: t.booking.farmSize, value: '${_n(b.farm!.sizeHectares!)} ${t.common.ha}'),
                      if (isOrder && b.deliveryMethod != null)
                        InfoRow(
                          icon: b.deliveryMethod == 'pickup' ? Ionicons.walkOutline : Ionicons.carOutline,
                          label: t.booking.delivery,
                          value: b.deliveryMethod == 'pickup' ? t.booking.deliveryPickup : t.booking.deliverySeller,
                        ),
                      if (isOrder && b.deliveryMethod == 'seller_delivery' && b.deliveryFee != null)
                        InfoRow(icon: Ionicons.cashOutline, label: t.booking.deliveryFee, value: fmtMoney(b.deliveryFee, b.currency)),
                      if ((b.cancellationFee ?? 0) > 0)
                        InfoRow(icon: Ionicons.alertCircleOutline, label: t.booking.cancellationFee, value: fmtMoney(b.cancellationFee, b.currency)),
                      if ((b.location?.address ?? '').isNotEmpty) InfoRow(icon: Ionicons.locationOutline, label: t.booking.address, value: b.location!.address),
                      if (!isOrder) InfoRow(icon: Ionicons.calendarOutline, label: t.booking.scheduled, value: fmtDateTime(b.scheduledFor)),
                      if (isCustomer && !terminal && b.status != 'pending' && b.status != 'in_progress' && b.cancellableUntil != null)
                        InfoRow(icon: Ionicons.alarmOutline, label: t.booking.freeCancelUntil, value: fmtDateTime(b.cancellableUntil)),
                      if (b.estimatedHectares != null)
                        InfoRow(icon: Ionicons.resizeOutline, label: t.booking.estSize, value: '${_n(b.estimatedHectares!)} ${t.common.ha}'),
                      if (b.estimatedHours != null) InfoRow(icon: Ionicons.timeOutline, label: t.book.estHours, value: _n(b.estimatedHours!)),
                      if (b.actualHectares != null)
                        InfoRow(icon: Ionicons.checkmarkOutline, label: t.booking.actualSize, value: '${_n(b.actualHectares!)} ${t.common.ha}'),
                      if ((b.notes ?? '').isNotEmpty) noteBlock(t.booking.notes, b.notes!),
                      if ((b.completionNotes ?? '').isNotEmpty) noteBlock(t.booking.completionNotes, b.completionNotes!),
                      if ((b.cancellationReason ?? '').isNotEmpty) noteBlock(t.booking.reason, b.cancellationReason!, color: context.c.danger),
                    ],
                  ),
                ),
                // Where the job is: the farm's outline (or its point), else the pin.
                if (_placeMap(context, b) case final map?) ...[gap, map],
                if (b.listing != null) ...[
                  gap,
                  AppCard(
                    onPressed: () => context.push(Routes.listing(b.listing!.id)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionHeader(t.booking.listing),
                        Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(color: context.c.primarySoft, shape: BoxShape.circle),
                              child: Icon(Ionicons.pricetag, size: 20, color: context.c.primary),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    b.listing!.title,
                                    style: const TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w700),
                                  ),
                                  MutedText(
                                    categoryName(b.listing!.category?.name, b.listing!.category?.slug).isNotEmpty
                                        ? categoryName(b.listing!.category?.name, b.listing!.category?.slug)
                                        : typeLabel(t, b.listing!.type),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Ionicons.chevronForward, size: 18, color: context.c.muted),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                if (counterparty != null) ...[
                  gap,
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionHeader(isCustomer ? t.booking.provider : t.booking.customer),
                        Row(
                          children: [
                            Avatar(name: counterparty.name, uri: counterparty.avatarUrl, size: 44),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    counterparty.name,
                                    style: const TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w700),
                                  ),
                                  Stars(value: counterparty.ratingAvg, count: counterparty.ratingCount, size: 12),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (convoId != null) ...[
                          const SizedBox(height: AppSpacing.md),
                          AppButton(
                            t.booking.message,
                            icon: Ionicons.chatbubbleOutline,
                            variant: ButtonVariant.outline,
                            onPressed: () => context.push(Routes.conversation(convoId)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                if (providerDone && !customerDone && !terminal) ...[
                  gap,
                  AppCard(
                    child: Row(
                      children: [
                        Icon(Ionicons.hourglassOutline, size: 22, color: context.c.amber),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: BodyText(
                            isCustomer ? t.booking.confirmDonePrompt : t.booking.awaitingCustomerConfirm,
                            style: const TextStyle(fontSize: AppFont.sm),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                gap,
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(t.booking.timeline),
                      InfoRow(icon: Ionicons.timeOutline, label: t.booking.requested, value: fmtDateTime(b.requestedAt)),
                      if (b.startedAt != null) InfoRow(icon: Ionicons.playOutline, label: t.booking.started, value: fmtDateTime(b.startedAt)),
                      if (b.completedAt != null) InfoRow(icon: Ionicons.flagOutline, label: t.booking.completed, value: fmtDateTime(b.completedAt)),
                      if (b.cancelledAt != null) InfoRow(icon: Ionicons.closeOutline, label: t.booking.cancelledAt, value: fmtDateTime(b.cancelledAt)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (actions.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, bottom + AppSpacing.md),
                decoration: BoxDecoration(
                  color: context.c.card,
                  border: Border(top: BorderSide(color: context.c.border)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (showStartWindowHint) ...[
                      MutedText(
                        t.booking.startWindowHint,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: AppFont.xs),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.sm),
                      AppButton(
                        actions[i].label,
                        icon: actions[i].icon,
                        variant: actions[i].variant,
                        full: true,
                        loading: actions[i].id == 'start' && _starting,
                        onPressed: actions[i].onTap,
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

IconData _statusIcon(String s) => switch (s) {
  'pending' => Ionicons.hourglassOutline,
  'accepted' || 'scheduled' => Ionicons.checkmarkCircleOutline,
  'in_progress' => Ionicons.syncOutline,
  'completed' => Ionicons.checkmarkDoneCircleOutline,
  'cancelled' || 'declined' => Ionicons.closeCircleOutline,
  _ => Ionicons.ellipseOutline,
};

String _statusHeadline(Booking b, Translations t) => switch (b.status) {
  'pending' => t.booking.waitingForProvider,
  'accepted' => t.booking.accepted,
  'scheduled' => t.booking.scheduledStatus,
  'in_progress' => t.booking.inProgress,
  'completed' => b.kind == 'order' ? t.booking.fulfilled : t.booking.completedStatus,
  'cancelled' => t.booking.cancelledStatus,
  'declined' => t.booking.declined,
  _ => b.status,
};

// ---------------------------------------------------------------- panels
/// Shared scaffolding: title, body, error, one primary action.
Future<void> _panelSheet(BuildContext context, Widget panel) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [panel]),
          ),
        ),
      ),
    );

/// The booking actions other screens reuse (the tractor job screen).
enum BookingPanel { pay, cancel, withdraw, complete, review }

/// Opens one booking action sheet. [reviewee]: whom a tractor-job review is for.
Future<void> openBookingPanel(
  BuildContext context,
  BookingPanel p,
  Booking b,
  VoidCallback onDone, {
  int? meId,
  ({int id, String name})? reviewee,
}) => _panelSheet(context, switch (p) {
      BookingPanel.pay => _PayPanel(booking: b, onDone: onDone),
      BookingPanel.cancel => _CancelPanel(booking: b, onDone: onDone, meId: meId),
      BookingPanel.withdraw => _WithdrawPanel(booking: b, onDone: onDone),
      BookingPanel.complete => _CompletePanel(booking: b, onDone: onDone),
      BookingPanel.review => _ReviewPanel(booking: b, onDone: onDone, reviewee: reviewee),
    });

class _PanelShell extends StatelessWidget {
  const _PanelShell({required this.title, required this.children, this.error});
  final String title;
  final List<Widget> children;
  final String? error;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        title,
        style: TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w800, color: context.c.foreground),
      ),
      for (final c in children) ...[const SizedBox(height: AppSpacing.md), c],
      if (error != null) ...[
        const SizedBox(height: AppSpacing.md),
        Text(
          error!,
          style: TextStyle(color: context.c.danger, fontSize: AppFont.sm),
        ),
      ],
    ],
  );
}

/// Runs a panel mutation: closes on success, shows the API message on failure.
mixin _PanelRunner<T extends StatefulWidget> on State<T> {
  bool busy = false;
  String? err;
  Future<void> runPanel(Future<void> Function() f, String fallback, VoidCallback onDone) async {
    setState(() {
      busy = true;
      err = null;
    });
    try {
      await f();
      onDone();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => err = e is ApiError ? e.message : fallback);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
}

class _AcceptPanel extends StatefulWidget {
  const _AcceptPanel({required this.booking, required this.onDone});
  final Booking booking;
  final VoidCallback onDone;
  @override
  State<_AcceptPanel> createState() => _AcceptPanelState();
}

class _AcceptPanelState extends State<_AcceptPanel> with _PanelRunner {
  late final _quote = TextEditingController(text: widget.booking.quotedPrice != null ? _n(widget.booking.quotedPrice!) : '');
  late final _fee = TextEditingController(text: widget.booking.deliveryFee != null ? _n(widget.booking.deliveryFee!) : '');
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final b = widget.booking;
    // Seller-delivery orders: the seller proposes the delivery fee here.
    final sellerDelivers = b.kind == 'order' && b.deliveryMethod == 'seller_delivery';
    return _PanelShell(
      title: b.kind == 'order' ? t.booking.acceptOrder : t.booking.acceptRequest,
      error: err,
      children: [
        MutedText(t.booking.setQuoteHint),
        AppField(
          label: t.booking.quotedPriceAzn,
          placeholder: t.common.optional,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          controller: _quote,
        ),
        if (sellerDelivers)
          AppField(
            label: t.booking.deliveryFeeAzn,
            placeholder: t.common.optional,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            controller: _fee,
          ),
        AppButton(
          t.booking.accept,
          icon: Ionicons.checkmark,
          full: true,
          loading: busy,
          onPressed: () => runPanel(
            () => BookingApi.accept(b.id, {
              'quoted_price': _quote.text.isEmpty ? null : _parse(_quote.text),
              'delivery_fee': sellerDelivers && _fee.text.isNotEmpty ? _parse(_fee.text) : null,
            }),
            t.booking.couldNotAccept,
            widget.onDone,
          ),
        ),
      ],
    );
  }
}

class _ProposePanel extends StatefulWidget {
  const _ProposePanel({required this.booking, required this.onDone});
  final Booking booking;
  final VoidCallback onDone;
  @override
  State<_ProposePanel> createState() => _ProposePanelState();
}

class _ProposePanelState extends State<_ProposePanel> with _PanelRunner {
  late final _price = TextEditingController(text: widget.booking.quotedPrice != null ? _n(widget.booking.quotedPrice!) : '');
  bool _changeTime = false;
  late DateTime _when = DateTime.tryParse(widget.booking.scheduledFor ?? '')?.toLocal() ?? DateTime.now().add(const Duration(days: 1));
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final b = widget.booking;
    final canSubmit = ((_parse(_price.text) ?? 0) > 0) || _changeTime;
    return _PanelShell(
      title: t.booking.proposePriceTitle,
      error: err,
      children: [
        MutedText(t.booking.proposePriceHint),
        AppField(
          label: t.booking.priceAzn,
          placeholder: t.booking.finalPricePlaceholder,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          controller: _price,
          onChanged: (_) => setState(() {}),
        ),
        if (b.kind != 'order') ...[
          Pressable(
            onPressed: () => setState(() => _changeTime = !_changeTime),
            child: Row(
              children: [
                Icon(_changeTime ? Ionicons.checkbox : Ionicons.squareOutline, size: 22, color: context.c.primary),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  t.booking.changeTimeToo,
                  style: const TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          if (_changeTime) WhenPicker(value: _when, onChange: (d) => setState(() => _when = d)),
        ],
        AppButton(
          t.booking.proposePrice,
          icon: Ionicons.swapHorizontal,
          full: true,
          loading: busy,
          onPressed: !canSubmit
              ? null
              : () => runPanel(
                  () => BookingApi.proposePrice(b.id, {
                    if (_price.text.isNotEmpty) 'price': _parse(_price.text),
                    if (_changeTime) 'scheduled_for': _when.toUtc().toIso8601String(),
                  }),
                  t.booking.couldNotPropose,
                  widget.onDone,
                ),
        ),
      ],
    );
  }
}

class _WithdrawPanel extends StatefulWidget {
  const _WithdrawPanel({required this.booking, required this.onDone});
  final Booking booking;
  final VoidCallback onDone;
  @override
  State<_WithdrawPanel> createState() => _WithdrawPanelState();
}

class _WithdrawPanelState extends State<_WithdrawPanel> with _PanelRunner {
  final _reason = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return _PanelShell(
      title: t.booking.withdraw,
      error: err,
      children: [
        MutedText(t.booking.withdrawHint),
        AppField(label: t.booking.reasonOptional, placeholder: t.booking.reasonPlaceholder, controller: _reason, maxLines: 4, minLines: 3),
        AppButton(
          t.booking.withdraw,
          icon: Ionicons.exitOutline,
          variant: ButtonVariant.danger,
          full: true,
          loading: busy,
          onPressed: () =>
              runPanel(() => BookingApi.withdraw(widget.booking.id, _reason.text.isEmpty ? null : _reason.text), t.booking.couldNotWithdraw, widget.onDone),
        ),
      ],
    );
  }
}

class _CompletePanel extends StatefulWidget {
  const _CompletePanel({required this.booking, required this.onDone});
  final Booking booking;
  final VoidCallback onDone;
  @override
  State<_CompletePanel> createState() => _CompletePanelState();
}

class _CompletePanelState extends State<_CompletePanel> with _PanelRunner {
  late final _ha = TextEditingController(text: widget.booking.estimatedHectares != null ? _n(widget.booking.estimatedHectares!) : '');
  late final _qty = TextEditingController(text: widget.booking.quantity != null ? _n(widget.booking.quantity!) : '');
  final _notes = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final b = widget.booking;
    final isOrder = b.kind == 'order';
    final tractor = b.kind == 'tractor_job';
    final locked = b.agreedPrice ?? b.quotedPrice;
    return _PanelShell(
      title: isOrder ? t.booking.fulfillOrder : (tractor ? t.booking.markDone : t.booking.completeAndInvoice),
      error: err,
      children: [
        // A tractor job is billed on the hectares entered here, not a fixed sum.
        if (locked != null && !tractor)
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(color: context.c.greenSoft, borderRadius: BorderRadius.circular(AppRadius.md)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MutedText(t.booking.agreedPrice),
                Text(
                  fmtMoney(locked, b.currency),
                  style: TextStyle(fontSize: AppFont.xl, fontWeight: FontWeight.w800, color: context.c.green),
                ),
                MutedText(t.booking.priceLockedHint, style: const TextStyle(fontSize: AppFont.xs)),
              ],
            ),
          ),
        isOrder
            ? AppField(
                label: t.booking.quantitySupplied,
                placeholder: t.common.optional,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                controller: _qty,
              )
            : AppField(
                label: t.booking.actualHectares,
                placeholder: tractor ? null : t.common.optional,
                hint: tractor ? t.tractorJob.capHint : null,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                controller: _ha,
              ),
        AppField(label: t.booking.completionNotes, placeholder: t.common.optional, controller: _notes, maxLines: 4, minLines: 3),
        AppButton(
          isOrder ? t.booking.markFulfilled : t.booking.markCompleted,
          icon: Ionicons.checkmarkDone,
          full: true,
          loading: busy,
          onPressed: () => runPanel(
            () => BookingApi.complete(b.id, {
              'actual_hectares': !isOrder && _ha.text.isNotEmpty ? _parse(_ha.text) : null,
              'quantity': isOrder && _qty.text.isNotEmpty ? _parse(_qty.text) : null,
              'completion_notes': _notes.text.isEmpty ? null : _notes.text,
            }),
            t.booking.couldNotComplete,
            widget.onDone,
          ),
        ),
      ],
    );
  }
}

class _ReviewPanel extends StatefulWidget {
  const _ReviewPanel({required this.booking, required this.onDone, this.reviewee});
  final Booking booking;
  final VoidCallback onDone;
  final ({int id, String name})? reviewee;
  @override
  State<_ReviewPanel> createState() => _ReviewPanelState();
}

class _ReviewPanelState extends State<_ReviewPanel> with _PanelRunner {
  int _rating = 5;
  final _comment = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return _PanelShell(
      title: widget.reviewee != null ? t.tractorJob.reviewPerson(name: widget.reviewee!.name) : t.booking.leaveReviewTitle,
      error: err,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 1; i <= 5; i++)
              Pressable(
                onPressed: () => setState(() => _rating = i),
                semanticLabel: context.t.common.stars(n: i),
                selected: i <= _rating,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(i <= _rating ? Ionicons.star : Ionicons.starOutline, size: 38, color: context.c.star),
                ),
              ),
          ],
        ),
        AppField(label: t.booking.comment, placeholder: t.booking.commentPlaceholder, controller: _comment, maxLines: 5, minLines: 3),
        AppButton(
          t.booking.submitReview,
          icon: Ionicons.send,
          full: true,
          loading: busy,
          onPressed: () => runPanel(
            () => BookingApi.review(widget.booking.id,
                rating: _rating, comment: _comment.text.isEmpty ? null : _comment.text, revieweeId: widget.reviewee?.id),
            t.booking.couldNotSubmitReview,
            widget.onDone,
          ),
        ),
      ],
    );
  }
}

const _methods = [
  ('cash', Ionicons.cashOutline),
  ('card', Ionicons.cardOutline),
  ('mobile_money', Ionicons.phonePortraitOutline),
  ('bank_transfer', Ionicons.businessOutline),
];

class _PayPanel extends StatefulWidget {
  const _PayPanel({required this.booking, required this.onDone});
  final Booking booking;
  final VoidCallback onDone;
  @override
  State<_PayPanel> createState() => _PayPanelState();
}

/// Escrow payment. Redirect rail: open the hosted page, then confirm when the
/// buyer comes back to the app (lifecycle resume) or taps "I paid".
class _PayPanelState extends State<_PayPanel> with WidgetsBindingObserver {
  String _method = 'card';
  String? _err;
  int? _pendingId;
  bool _paying = false, _confirming = false, _polling = false;

  Booking get b => widget.booking;
  double get _amount => b.totalDue ?? b.finalPrice ?? b.agreedPrice ?? b.quotedPrice ?? 0;
  bool get _isFee => b.status == 'cancelled';

  /// Tractor jobs: cash after the work or a bank transfer to us; card and the
  /// farm card are "Tezliklə" (the server refuses them).
  bool get _cardOnly => b.kind == 'tractor_job';
  String? _tractorMethod;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed && _pendingId != null) _poll();
  }

  Future<void> _done() async {
    final t = context.t;
    celebrate(Wins.paymentDone);
    widget.onDone();
    final nav = Navigator.of(context);
    nav.pop();
    // A tractor job says it on the screen ("Pul qorunur"): no second dialog.
    if (_cardOnly) {
      showToast(nav.context, _isFee ? t.booking.paymentComplete : t.booking.escrowHeldTitle);
      return;
    }
    await showAlert(nav.context, _isFee ? t.booking.paymentComplete : t.booking.escrowHeldTitle, _isFee ? t.booking.paymentRecorded : t.booking.escrowHeldBody);
  }

  Future<void> _pay() async {
    final t = context.t;
    setState(() {
      _paying = true;
      _err = null;
    });
    try {
      final p = await BookingApi.pay(b.id, {'amount': _amount, 'method': _cardOnly ? _tractorMethod : _method, 'currency': b.currency ?? 'AZN'});
      if (_cardOnly && p.checkoutUrl == null && mounted) {
        // Cash: the job is ready now. Bank: an admin confirms the transfer.
        final cash = _tractorMethod == 'cash';
        if (cash) celebrate(Wins.paymentDone);
        widget.onDone();
        final nav = Navigator.of(context);
        nav.pop();
        showToast(nav.context, cash ? t.payMethod.cashDone : t.payMethod.bankDone);
        return;
      }
      if (p.checkoutUrl != null && p.checkoutUrl!.isNotEmpty) {
        setState(() => _pendingId = p.id);
        final ok = await launchUrl(Uri.parse(p.checkoutUrl!), mode: LaunchMode.externalApplication);
        if (!ok && mounted) setState(() => _err = t.booking.paymentFailed);
      } else {
        await _done(); // instant rail: already funded
      }
    } on ApiError catch (e) {
      setState(() => _err = e.message);
    } catch (_) {
      setState(() => _err = t.booking.paymentFailed);
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  Future<void> _poll() async {
    final t = context.t;
    if (_pendingId == null || _polling) return;
    _polling = true;
    setState(() {
      _confirming = true;
      _err = null;
    });
    try {
      var p = await BookingApi.confirmPayment(_pendingId!);
      // The webhook may still be settling; give it a few tries.
      for (var i = 0; i < 4 && p.status == 'processing'; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 1500));
        p = await BookingApi.confirmPayment(_pendingId!);
      }
      if (!mounted) return;
      if (p.status == 'held' || p.status == 'completed') {
        await _done();
      } else if (p.status == 'failed') {
        setState(() => _err = t.booking.paymentDeclined);
      } else {
        setState(() => _err = t.booking.paymentStillProcessing);
      }
    } on ApiError catch (e) {
      if (mounted) setState(() => _err = e.message);
    } finally {
      _polling = false;
      if (mounted) setState(() => _confirming = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    if (_pendingId != null) {
      return _PanelShell(
        title: t.booking.completingPayment,
        error: _err,
        children: [
          MutedText(t.booking.completePaymentInBrowser),
          AppButton(t.booking.iPaidCheckStatus, icon: Ionicons.refresh, full: true, loading: _confirming, onPressed: _poll),
        ],
      );
    }
    String label(String m) => switch (m) {
      'cash' => t.booking.methodCash,
      'card' => t.booking.methodCard,
      'mobile_money' => t.booking.methodMobile,
      _ => t.booking.methodBank,
    };
    if (_cardOnly) {
      final pm = t.payMethod;
      final m = _tractorMethod;
      return _PanelShell(
        title: '${t.booking.pay} ${fmtMoney(_amount, b.currency)}',
        error: _err,
        children: [
          Text(pm.title, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
          LayoutBuilder(
            builder: (context, c) {
              final w = (c.maxWidth - AppSpacing.sm) / 2;
              return Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
                for (final (method, icon, enabled) in tractorPayMethods)
                  SizedBox(
                    width: w,
                    child: PayMethodCard(
                      method: method,
                      icon: icon,
                      enabled: enabled,
                      selected: m == method,
                      onPressed: () => setState(() {
                        _tractorMethod = method;
                        _err = null;
                      }),
                    ),
                  ),
              ]);
            },
          ),
          if (m == 'cash') ...[
            MutedText(pm.cashNote),
            AppButton(pm.cashCta, icon: Ionicons.cashOutline, full: true, large: true, loading: _paying, onPressed: _pay),
          ],
          if (m == 'bank_transfer') ...[
            MutedText(pm.bankNote),
            BankDetailsCard(amount: _amount, currency: b.currency),
            AppButton(pm.bankCta, icon: Ionicons.checkmarkDone, full: true, large: true, loading: _paying, onPressed: _pay),
          ],
        ],
      );
    }
    return _PanelShell(
      title: '${t.booking.pay} ${fmtMoney(_amount, b.currency)}',
      error: _err,
      children: [
        if (!_isFee) MutedText(t.booking.escrowNote),
        MutedText(t.booking.choosePaymentMethod),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final m in _methods)
              Pressable(
                onPressed: () => setState(() => _method = m.$1),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                  decoration: BoxDecoration(
                    color: _method == m.$1 ? context.c.primarySoft : context.c.card,
                    border: Border.all(color: _method == m.$1 ? context.c.primary : context.c.border, width: 1.5),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(m.$2, size: 18, color: _method == m.$1 ? context.c.primary : context.c.muted),
                      const SizedBox(width: 8),
                      Text(
                        label(m.$1),
                        style: TextStyle(fontWeight: FontWeight.w600, color: _method == m.$1 ? context.c.primary : context.c.foreground),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        AppButton('${t.booking.pay} ${fmtMoney(_amount, b.currency)}', icon: Ionicons.lockClosed, full: true, loading: _paying, onPressed: _pay),
      ],
    );
  }
}

class _CancelPanel extends StatefulWidget {
  const _CancelPanel({required this.booking, required this.onDone, required this.meId});
  final Booking booking;
  final VoidCallback onDone;
  final int? meId;
  @override
  State<_CancelPanel> createState() => _CancelPanelState();
}

class _CancelPanelState extends State<_CancelPanel> with _PanelRunner {
  final _reason = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final b = widget.booking;
    final declining = widget.meId != null && widget.meId == b.provider?.id && b.status == 'pending';
    final reason = _reason.text.isEmpty ? null : _reason.text;
    return _PanelShell(
      title: declining ? t.booking.declineRequest : t.booking.cancel,
      error: err,
      children: [
        MutedText(declining ? t.booking.declineReasonHint : t.booking.cancelHint),
        if (!declining && b.status != 'pending' && b.cancellableUntil != null)
          _past(b.cancellableUntil) && b.agreedPrice != null
              // Past the free window with a committed price: warn about the fee.
              ? Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(color: context.c.dangerSoft, borderRadius: BorderRadius.circular(AppRadius.md)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Ionicons.alertCircle, size: 18, color: context.c.danger),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          t.booking.lateCancelWarning,
                          style: TextStyle(fontSize: AppFont.sm, color: context.c.danger),
                        ),
                      ),
                    ],
                  ),
                )
              : MutedText('${t.booking.freeCancelUntil}: ${fmtDateTime(b.cancellableUntil)}', style: const TextStyle(fontSize: AppFont.xs)),
        AppField(label: t.booking.reasonOptional, placeholder: t.booking.reasonPlaceholder, controller: _reason, maxLines: 4, minLines: 3),
        AppButton(
          declining ? t.booking.decline : t.booking.cancel,
          icon: Ionicons.closeCircle,
          variant: ButtonVariant.danger,
          full: true,
          loading: busy,
          onPressed: () =>
              runPanel(() => declining ? BookingApi.decline(b.id, reason) : BookingApi.cancel(b.id, reason), t.booking.actionFailed, widget.onDone),
        ),
      ],
    );
  }
}

/// A read-only map of where the order happens, or null when there's no place.
Widget? _placeMap(BuildContext context, Booking b) {
  final t = context.t;
  final farm = b.farm;
  final loc = b.location;
  final Widget map;
  final String title;
  if (farm != null) {
    title = farm.name;
    map = farm.boundary != null
        ? MapPicker(
            mode: MapMode.polygon,
            readOnly: true,
            centerLat: farm.latitude,
            centerLng: farm.longitude,
            initialBoundary: farm.boundary!.toJson(),
            height: 200,
          )
        : MapPicker(
            mode: MapMode.point,
            readOnly: true,
            centerLat: farm.latitude,
            centerLng: farm.longitude,
            initialPoint: PointResult(farm.latitude, farm.longitude),
            height: 200,
          );
  } else if (loc?.lat != null && loc?.lng != null) {
    title = t.book.locationLabel;
    map = MapPicker(mode: MapMode.point, readOnly: true, centerLat: loc!.lat!, centerLng: loc.lng!, initialPoint: PointResult(loc.lat!, loc.lng!), height: 200);
  } else {
    return null;
  }
  return AppCard(
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [SectionHeader(title), map]),
  );
}
