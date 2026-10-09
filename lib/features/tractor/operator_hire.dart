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
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/dialogs.dart';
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
  const OperatorSection({super.key, required this.job});
  final Booking job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = job;
    if (!_open.contains(b.stage) && b.operator == null) return const SizedBox.shrink();
    if (b.operator == null) {
      return b.myRole == 'provider' ? _Hire(job: b) : AppCard(child: MutedText(context.t.tractorJob.hintWaitOperator));
    }
    return _Assigned(job: b);
  }
}

class _Hire extends ConsumerStatefulWidget {
  const _Hire({required this.job});
  final Booking job;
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
        return AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(j.operator, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
            const SizedBox(height: AppSpacing.sm),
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
          ]),
        );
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
  OperatorCandidate? _picked;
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
    final phone = op.phone;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(j.operator, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
        const SizedBox(height: AppSpacing.sm),
        Row(children: [
          Avatar(name: op.name, uri: op.avatarUrl, size: 40),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(op.name, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
              if ((op.ratingCount ?? 0) > 0) Stars(value: op.ratingAvg, count: op.ratingCount, size: 12),
            ]),
          ),
          if (!mine && phone != null && phone.isNotEmpty)
            AppButton(j.call, small: true, icon: Ionicons.call, variant: ButtonVariant.outline,
                onPressed: () => unawaited(launchUrl(Uri.parse('tel:${phone.replaceAll(RegExp(r'[^0-9+]'), '')}')))),
        ]),
        if (!mine && (phone == null || phone.isEmpty) && b.myRole == 'customer' && b.stage != 'cancelled') ...[
          const SizedBox(height: AppSpacing.xs),
          MutedText(j.phoneAfterFunding),
        ],
        if (b.myRole != 'customer' && (b.operatorRatePerHa ?? 0) > 0) ...[
          const SizedBox(height: AppSpacing.sm),
          InfoRow(
            icon: Ionicons.wallet,
            label: mine ? j.yourPay : j.operatorPay,
            value: '${fmtMoney(b.operatorPay)} · ${j.perHa(price: trimNum(b.operatorRatePerHa!))}',
          ),
        ],
        if (mine && _open.contains(b.stage)) ...[
          const SizedBox(height: AppSpacing.sm),
          AppButton(j.withdrawOperator, small: true, variant: ButtonVariant.outline, loading: _busy, onPressed: _busy ? null : _withdraw),
        ],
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
    return Scaffold(
      appBar: AppBar(title: Text(j.invitesTitle)),
      body: !approved
          ? EmptyState(icon: Ionicons.timeOutline, title: j.notApprovedOperator,
              action: AppButton(t.accountTypes.complete, variant: ButtonVariant.outline, onPressed: () => context.push(Routes.operatorSetup)))
          : QueryBuilder<List<OperatorInvite>>(
              queryKey: const ['tractor-invites'],
              fetch: TractorApi.invites,
              refetchInterval: const Duration(seconds: 30),
              builder: (context, q) {
                if (q.loading && q.data == null) return const LoadingView();
                final items = q.data ?? const <OperatorInvite>[];
                return RefreshIndicator(
                  onRefresh: q.refetch,
                  child: items.isEmpty
                      ? ListView(children: [SizedBox(height: 320, child: EmptyState(icon: Ionicons.mailOpenOutline, title: j.invitesEmpty))])
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (_, i) => _InviteCard(invite: items[i]),
                        ),
                );
              },
            ),
    );
  }
}

class _InviteCard extends StatefulWidget {
  const _InviteCard({required this.invite});
  final OperatorInvite invite;
  @override
  State<_InviteCard> createState() => _InviteCardState();
}

class _InviteCardState extends State<_InviteCard> {
  String? _busy;

  Future<void> _respond(String action) async {
    final i = widget.invite;
    setState(() => _busy = action);
    try {
      if (action == 'accept') {
        await TractorApi.acceptInvite(i.id);
      } else {
        await TractorApi.declineInvite(i.id);
      }
      _refresh(i.bookingId);
      if (!mounted) return;
      if (action == 'accept') {
        showToast(context, context.t.tractorJob.inviteAccepted);
        unawaited(context.push(Routes.booking(i.bookingId)));
      }
    } catch (e) {
      if (mounted) showToast(context, _err(context, e));
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final j = t.tractorJob;
    final i = widget.invite;
    final job = i.job;
    final live = i.status == 'pending';
    final tr = job.tractor;
    return AppCard(
      onPressed: i.status == 'accepted' ? () => context.push(Routes.booking(i.bookingId)) : null,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Text(categoryName(job.category?.name, job.category?.slug),
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: AppFont.md, color: context.c.foreground)),
          ),
          if (live)
            Text(j.perHa(price: trimNum(i.ratePerHa)), style: TextStyle(fontWeight: FontWeight.w800, color: context.c.primary))
          else
            AppBadge(j.inviteStatus[i.status] ?? i.status, tone: i.status == 'accepted' ? StatusTone.green : StatusTone.gray),
        ]),
        const SizedBox(height: 2),
        MutedText([
          '${trimNum(job.hectares)} ${t.common.ha}',
          dateRange(job.startDate, job.endDate),
          if (i.distanceKm != null) j.distance(km: trimNum(i.distanceKm!)),
        ].join(' · ')),
        if ((job.place ?? '').isNotEmpty) MutedText(job.place!),
        if (tr != null) MutedText(tractorLabel(tr.name, tr.make, tr.model, tr.horsepower)),
        if (i.owner != null) MutedText('${j.owner}: ${i.owner!.name}'),
        const SizedBox(height: AppSpacing.xs),
        Text(j.payTotal(total: trimNum(i.totalPay)), style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
        if (live) ...[
          MutedText(j.inviteExpires(time: fmtDateTime(i.expiresAt))),
          const SizedBox(height: AppSpacing.sm),
          Row(children: [
            Expanded(
              child: AppButton(j.decline, variant: ButtonVariant.outline, loading: _busy == 'decline',
                  onPressed: _busy != null ? null : () => _respond('decline')),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: AppButton(j.accept, icon: Ionicons.checkmark, loading: _busy == 'accept',
                  onPressed: _busy != null ? null : () => _respond('accept')),
            ),
          ]),
        ],
      ]),
    );
  }
}
