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

class TractorJobActions extends StatefulWidget {
  const TractorJobActions({super.key, required this.job, required this.me});
  final Booking job;
  final int? me;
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

    final children = <Widget>[
      if (const ['awaiting_confirmation', 'completed'].contains(stage)) _Settlement(job: b),

      // A late cancel: the escrow went back, the fee is paid on its own.
      if (stage == 'cancelled' && (b.cancellationFee ?? 0) > 0) ...[
        AppCard(child: InfoRow(icon: Ionicons.alertCircleOutline, label: t.booking.cancellationFee, value: fmtMoney(b.cancellationFee, b.currency))),
        if (role == 'customer' && !(b.isPaid ?? false))
          AppButton(t.booking.payCancellationFee, icon: Ionicons.cardOutline, full: true, onPressed: () => _open(BookingPanel.pay)),
      ],

      // The farmer.
      if (role == 'customer' && stage == 'awaiting_funding')
        AppButton(t.booking.payIntoEscrow, icon: Ionicons.lockClosed, full: true, onPressed: () => _open(BookingPanel.pay)),
      if (role == 'customer' && stage == 'awaiting_confirmation')
        AppButton(t.booking.confirmDone, icon: Ionicons.checkmarkDone, full: true, loading: _busy == 'confirm',
            onPressed: _busy != null ? null : () => _confirm(b)),

      // Whoever works it.
      if (works && stage == 'ready') ...[
        AppButton(t.booking.startJob, icon: Ionicons.play, full: true, loading: _busy == 'start',
            onPressed: _busy != null || !canStart ? null : () => _run('start', () => BookingApi.start(b.id))),
        if (!canStart) MutedText(j.canStartOn(date: fmtDate(b.startDate))),
      ],
      // On the work days, whoever works it can reach the farmer.
      if (works && const ['ready', 'in_progress'].contains(stage) && (b.customer?.phone ?? '').isNotEmpty)
        AppButton(j.callFarmer, icon: Ionicons.call, variant: ButtonVariant.outline, full: true,
            onPressed: () => unawaited(launchUrl(Uri.parse('tel:${b.customer!.phone!.replaceAll(RegExp(r'[^0-9+]'), '')}')))),
      if (works && stage == 'in_progress')
        AppButton(t.booking.markDone, icon: Ionicons.checkmarkDone, full: true, onPressed: () => _open(BookingPanel.complete)),
      if (works && stage == 'awaiting_confirmation') MutedText(t.booking.nextWaitingCustomerConfirm),

      // Reviews, one per person.
      if (stage == 'completed')
        for (final r in b.reviewTargets ?? const <ReviewTarget>[])
          if (!r.reviewed)
            AppButton(j.reviewPerson(name: r.name), icon: Ionicons.starOutline, variant: ButtonVariant.outline, full: true,
                onPressed: () => _open(BookingPanel.review, reviewee: (id: r.id, name: r.name))),

      // Backing out before the work.
      if (role == 'customer' && const ['open', 'needs_operator', 'awaiting_funding', 'ready'].contains(stage))
        AppButton(t.booking.cancel, icon: Ionicons.closeCircleOutline, variant: ButtonVariant.danger, full: true,
            onPressed: () => _open(BookingPanel.cancel)),
      if (role == 'provider' && const ['needs_operator', 'awaiting_funding', 'ready'].contains(stage))
        AppButton(j.withdrawJob, icon: Ionicons.exitOutline, variant: ButtonVariant.outline, full: true, onPressed: () => _withdraw(b)),
    ];
    if (children.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final c in children) Padding(padding: const EdgeInsets.only(bottom: AppSpacing.sm), child: c),
    ]);
  }

  Future<void> _confirm(Booking b) async {
    final t = context.t;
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
