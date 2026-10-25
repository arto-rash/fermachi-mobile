// What each side does next on a tractor job (FLOWS.md "Traktor işi" → Money):
// the farmer pays once the operator is set and confirms the work; the owner
// or operator starts on the first work day and marks it done with the hectares
// worked; the bill is the actual area, capped at what was paid.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/api_error.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/ui.dart';
import '../bookings/booking_detail_screen.dart';
import 'tractor_order_screen.dart';

/// [JobActionsPart.main]: the one thing to press now (it sits inside the
/// next-step card). [JobActionsPart.rest]: the bill and backing out.
enum JobActionsPart { main, rest }

class TractorJobActions extends StatefulWidget {
  const TractorJobActions({super.key, required this.job, required this.me, this.part = JobActionsPart.rest});
  final Booking job;
  final int? me;
  final JobActionsPart part;
  @override
  State<TractorJobActions> createState() => _TractorJobActionsState();
}

class _TractorJobActionsState extends State<TractorJobActions> {
  String? _busy;

  void _refresh() {
    queryClient.invalidate(Qk.booking(widget.job.id));
    queryClient.invalidate(const ['bookings']);
  }

  Future<void> _run(String key, Future<Object?> Function() f) async {
    setState(() => _busy = key);
    try {
      await f();
      _refresh();
    } catch (e) {
      if (mounted) showToast(context, e is ApiError ? (e.errors?.values.first.first ?? e.message) : context.t.common.error);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  void _open(BookingPanel p, {({int id, String name})? reviewee}) =>
      unawaited(openBookingPanel(context, p, widget.job, _refresh, meId: widget.me, reviewee: reviewee));

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final j = t.tractorJob;
    final b = widget.job;
    final role = b.myRole;
    final stage = b.stage;
    final works = role == 'provider' || role == 'operator';
    final startable = DateTime.tryParse(b.startableAt ?? '');
    final canStart = startable == null || !DateTime.now().isBefore(startable);

    final main = <Widget>[
      if (stage == 'cancelled' && (b.cancellationFee ?? 0) > 0 && role == 'customer' && !(b.isPaid ?? false))
        AppButton(t.booking.payCancellationFee, icon: Ionicons.cardOutline, full: true, onPressed: () => _open(BookingPanel.pay)),

      // The farmer.
      if (role == 'customer' && stage == 'awaiting_funding')
        AppButton(t.kiss.payCard(amount: fmtMoney(b.totalDue ?? b.agreedPrice)), icon: Ionicons.walletOutline, variant: ButtonVariant.accent,
            large: true, full: true, onPressed: () => _open(BookingPanel.pay)),
      if (role == 'customer' && stage == 'awaiting_confirmation')
        AppButton(t.booking.confirmDone, icon: Ionicons.checkmarkDone, variant: ButtonVariant.accent, large: true, full: true,
            loading: _busy == 'confirm', onPressed: _busy != null ? null : () => _confirm(b)),

      // Whoever works it.
      if (works && stage == 'ready') ...[
        AppButton(t.booking.startJob, icon: Ionicons.play, variant: ButtonVariant.accent, large: true, full: true, loading: _busy == 'start',
            onPressed: _busy != null || !canStart ? null : () => _run('start', () => BookingApi.start(b.id))),
        if (!canStart) MutedText(j.canStartOn(date: fmtDate(b.startDate))),
      ],
      if (works && stage == 'in_progress')
        AppButton(t.booking.markDone, icon: Ionicons.checkmarkDone, variant: ButtonVariant.accent, large: true, full: true,
            onPressed: () => _open(BookingPanel.complete)),

      // Reviews: one sheet with a row of stars per person.
      if (stage == 'completed' && (b.reviewTargets ?? const <ReviewTarget>[]).any((r) => !r.reviewed))
        AppButton(t.booking.leaveReview, icon: Ionicons.star, variant: ButtonVariant.accent, large: true, full: true,
            onPressed: () => unawaited(showReviewSheet(context, b, _refresh))),
    ];

    final rest = <Widget>[
      if (const ['awaiting_confirmation', 'completed'].contains(stage)) _Settlement(job: b),
      // A late cancel: the escrow went back, the fee is paid on its own.
      if (stage == 'cancelled' && (b.cancellationFee ?? 0) > 0)
        AppCard(child: InfoRow(icon: Ionicons.alertCircleOutline, label: t.booking.cancellationFee, value: fmtMoney(b.cancellationFee, b.currency))),
      // On the work days, whoever works it can reach the farmer.
      if (works && const ['ready', 'in_progress'].contains(stage) && (b.customer?.phone ?? '').isNotEmpty)
        AppButton(j.callFarmer, icon: Ionicons.call, variant: ButtonVariant.outline, full: true,
            onPressed: () => unawaited(launchUrl(Uri.parse('tel:${b.customer!.phone!.replaceAll(RegExp(r'[^0-9+]'), '')}')))),

      // Backing out before the work.
      if (role == 'customer' && const ['open', 'needs_operator', 'awaiting_funding', 'ready'].contains(stage))
        AppButton(t.booking.cancel, icon: Ionicons.closeCircleOutline, variant: ButtonVariant.warn, full: true,
            onPressed: () => _open(BookingPanel.cancel)),
      if (role == 'provider' && const ['needs_operator', 'awaiting_funding', 'ready'].contains(stage))
        AppButton(j.withdrawJob, icon: Ionicons.exitOutline, variant: ButtonVariant.outline, full: true, onPressed: () => _withdraw(b)),
    ];
    final children = widget.part == JobActionsPart.main ? main : rest;
    if (children.isEmpty) return const SizedBox.shrink();
    final isMain = widget.part == JobActionsPart.main;
    return Padding(
      padding: EdgeInsets.only(top: isMain ? AppSpacing.md : 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final (i, c) in children.indexed)
          Padding(padding: EdgeInsets.only(bottom: isMain && i == children.length - 1 ? 0 : AppSpacing.sm), child: c),
      ]),
    );
  }

  Future<void> _confirm(Booking b) async {
    final t = context.t;
    // Releases the held money: the one question worth asking.
    final ok = await showConfirm(context, title: t.tractorJob.confirmWork, message: t.booking.confirmDoneBody, confirmLabel: t.booking.confirmDoneCta);
    if (ok) await _run('confirm', () => BookingApi.confirmDone(b.id));
  }

  Future<void> _withdraw(Booking b) async {
    final j = context.t.tractorJob;
    final ok = await showConfirm(context, title: j.withdrawJob, message: j.withdrawJobHint, confirmLabel: j.withdrawJob, destructive: true);
    if (ok) await _run('withdraw', () => BookingApi.withdraw(b.id));
  }
}

/// The bill: hectares worked (capped at paid), the amount, any refund, and
/// what each side gets.
class _Settlement extends StatelessWidget {
  const _Settlement({required this.job});
  final Booking job;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final j = t.tractorJob;
    final b = job;
    final ha = t.common.ha;
    final paid = b.agreedPrice ?? 0;
    final billedHa = b.billedHectares ?? b.estimatedHectares ?? 0;
    final bill = b.finalPrice ?? (billedHa * (b.pricePerHa ?? 0) * 100).roundToDouble() / 100;
    final refund = b.stage == 'completed' ? (b.refundedAmount ?? 0) : ((paid - bill) * 100).roundToDouble() / 100;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(j.settlement, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
        const SizedBox(height: AppSpacing.xs),
        InfoRow(
          icon: Ionicons.resize,
          label: j.worked,
          value: '${trimNum(b.actualHectares ?? billedHa)} $ha${(b.actualHectares ?? 0) > (b.estimatedHectares ?? 0) ? ' (${trimNum(billedHa)})' : ''}',
        ),
        InfoRow(icon: Ionicons.receipt, label: j.bill, value: fmtMoney(bill)),
        // The refund is the farmer's.
        if (refund > 0.009 && b.myRole == 'customer') InfoRow(icon: Ionicons.returnDownBack, label: b.stage == 'completed' ? j.refunded : j.refundBack, value: fmtMoney(refund)),
        if (b.myRole == 'provider' && b.ownerNet != null) InfoRow(icon: Ionicons.wallet, label: j.ownerNet, value: fmtMoney(b.ownerNet)),
        if (b.myRole == 'operator' && b.operatorPay != null) InfoRow(icon: Ionicons.wallet, label: j.yourPay, value: fmtMoney(b.operatorPay)),
        if ((b.actualHectares ?? 0) > (b.estimatedHectares ?? 0)) MutedText(j.capHint),
      ]),
    );
  }
}

/// One sheet for every review on a job: a row of stars per person (owner,
/// driver), one comment, one send.
Future<void> showReviewSheet(BuildContext context, Booking job, VoidCallback onDone) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: _ReviewSheet(job: job, onDone: onDone),
      ),
    );

class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet({required this.job, required this.onDone});
  final Booking job;
  final VoidCallback onDone;
  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  late final List<ReviewTarget> _people = (widget.job.reviewTargets ?? const <ReviewTarget>[]).where((r) => !r.reviewed).toList();
  late final Map<int, int> _stars = {for (final r in _people) r.id: 5};
  final _comment = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final t = context.t;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final comment = _comment.text.trim();
      for (final r in _people) {
        await BookingApi.review(widget.job.id, rating: _stars[r.id]!, comment: comment.isEmpty ? null : comment, revieweeId: r.id);
      }
      widget.onDone();
      if (!mounted) return;
      final nav = Navigator.of(context);
      nav.pop();
      showToast(nav.context, t.kiss.reviewSent);
    } catch (e) {
      if (mounted) setState(() => _error = e is ApiError ? e.message : t.booking.couldNotSubmitReview);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final k = context.c;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t.kiss.reviewTitle, style: context.tt.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: AppSpacing.md),
        for (final r in _people) ...[
          Text(r.name, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: k.foreground)),
          Row(children: [
            for (var i = 1; i <= 5; i++)
              Pressable(
                onPressed: () => setState(() => _stars[r.id] = i),
                semanticLabel: '${r.name}: ${t.common.stars(n: i)}',
                selected: i <= _stars[r.id]!,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(i <= _stars[r.id]! ? Ionicons.star : Ionicons.starOutline, size: 36, color: k.star),
                ),
              ),
          ]),
          const SizedBox(height: AppSpacing.sm),
        ],
        AppField(label: t.booking.comment, placeholder: t.booking.commentPlaceholder, controller: _comment, minLines: 2, maxLines: 5),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(_error!, style: TextStyle(color: k.danger, fontSize: AppFont.sm)),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppButton(t.kiss.send, icon: Ionicons.send, full: true, large: true, loading: _saving, onPressed: _saving || _people.isEmpty ? null : _send),
      ]),
    );
  }
}
