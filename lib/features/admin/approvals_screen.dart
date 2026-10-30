// Owner and operator approvals (FLOWS.md "Traktor işi" → Admin): the owner's
// company and VÖEN, the operator's licence and machines, approve or reject
// with a reason the member sees. The same card sits on the user screen.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/routes.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/chips.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/ui.dart';
import '../tractor/tractor_order_screen.dart';
import 'admin_common.dart';

class AdminApprovalsScreen extends StatefulWidget {
  const AdminApprovalsScreen({super.key});

  @override
  State<AdminApprovalsScreen> createState() => _AdminApprovalsScreenState();
}

class _AdminApprovalsScreenState extends State<AdminApprovalsScreen> {
  /// owner | operator | tractor, or everything.
  String? _type;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final a = t.adminTractor;
    final filters = <(String?, String)>[(null, t.common.all), ('owner', a.owner), ('operator', a.operator), ('tractor', a.filterTractor)];
    return Scaffold(
      appBar: AppBar(title: Text(a.approvalsTitle)),
      body: Column(children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          child: Row(children: [
            for (final (key, label) in filters)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: Pill(label, active: _type == key, onPressed: () => setState(() => _type = key)),
              ),
          ]),
        ),
        Expanded(child: _list()),
      ]),
    );
  }

  Widget _list() => QueryBuilder<List<TractorAccount>>(
        queryKey: ['admin', 'tractor-approvals', _type],
        fetch: () => AdminApi.tractorApprovals(_type),
        builder: (context, q) {
          if (q.loading && q.data == null) return const LoadingView();
          if (q.error != null && q.data == null) return ErrorView(message: adminErr(context, q.error), onRetry: q.refetch);
          final items = q.data ?? const <TractorAccount>[];
          return RefreshIndicator(
            onRefresh: q.refetch,
            child: items.isEmpty
                ? ListView(children: [SizedBox(height: 360, child: EmptyState(icon: Ionicons.checkmarkDoneOutline, title: context.t.adminTractor.approvalsEmpty))])
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxl),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                    itemBuilder: (_, i) => TractorAccountCard(account: items[i]),
                  ),
          );
        },
      );
}

/// One account's tractor side, with the decision for whatever is waiting.
class TractorAccountCard extends StatelessWidget {
  const TractorAccountCard({super.key, required this.account, this.linkUser = true, this.showTractors = true});
  final TractorAccount account;
  final bool linkUser;

  /// Off on the user screen, which lists the tractors on its own.
  final bool showTractors;

  @override
  Widget build(BuildContext context) {
    final a = context.t.adminTractor;
    final acc = account;
    final u = acc.user;
    final p = acc.operator?.profile;
    final head = Row(children: [
      Avatar(name: u.name, uri: u.avatarUrl, size: 44),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(u.name, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
          MutedText(u.phone ?? u.email ?? '–', maxLines: 1),
        ]),
      ),
      if (acc.tractorStrikes > 0) AppBadge('${a.strikes}: ${acc.tractorStrikes}', tone: StatusTone.red),
    ]);
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (linkUser) Pressable(onPressed: () => context.push(Routes.adminUser(u.id)), semanticLabel: u.name, child: head) else head,
        if (acc.owner case final o?) ...[
          const SizedBox(height: AppSpacing.md),
          _Side(
            userId: u.id,
            side: 'owner',
            title: a.owner,
            status: o.status,
            submittedAt: o.submittedAt,
            reason: o.rejectionReason,
            rows: [
              (Ionicons.peopleOutline, a.kind, o.kind == 'person' ? context.t.ownerSetup.kindPerson : context.t.ownerSetup.kindCompany),
              if (o.kind == 'person')
                (Ionicons.idCardOutline, a.fin, o.fin ?? '–')
              else ...[
                (Ionicons.businessOutline, a.company, o.businessName ?? '–'),
                (Ionicons.documentTextOutline, a.voen, o.voen ?? '–'),
              ],
              (Ionicons.speedometerOutline, a.drivesSelf, o.drivesSelf ? a.yes : a.no),
              (Icons.agriculture, a.tractors, '${o.tractors}'),
            ],
            docs: [
              if (o.hasIdDocument) ('id', a.idDocument),
              if (o.drivesSelf && (acc.operator?.hasLicenceDocument ?? false)) ('licence', a.licenceDocument),
            ],
            // Sent together with the operator side: one click decides both.
            both: o.drivesSelf && acc.operator?.status == 'pending',
            extra: showTractors ? _TractorList(tractors: o.tractorList ?? acc.tractorList ?? const []) : null,
          ),
        ],
        if (acc.operator case final op?) ...[
          const SizedBox(height: AppSpacing.md),
          _Side(
            userId: u.id,
            side: 'operator',
            title: a.operator,
            status: op.status,
            submittedAt: op.submittedAt,
            reason: op.rejectionReason,
            photo: p?.licencePhotoUrl,
            docs: [
              // The ID card is the person's: it stays when the owner side is off.
              if (acc.owner == null && (acc.hasIdDocument ?? false)) ('id', a.idDocument),
              if (!(acc.owner?.drivesSelf ?? false) && op.hasLicenceDocument) ('licence', a.licenceDocument),
            ],
            // Decided with the owner side when they were sent together.
            decidable: !((acc.owner?.drivesSelf ?? false) && acc.owner?.status == 'pending'),
            rows: [
              (Ionicons.idCardOutline, a.licenceNumber, p?.licenceNumber ?? '–'),
              (Ionicons.timeOutline, a.experience, p?.experienceYears != null ? a.years(n: p!.experienceYears!) : '–'),
              (Ionicons.constructOutline, a.machines, (p?.machineTypes ?? const <Category>[]).map((c) => categoryName(c.name, c.slug)).join(', ').ifEmpty('–')),
              (Ionicons.navigateOutline, a.radius, p != null ? '${p.radiusKm} km' : '–'),
              (Ionicons.cashOutline, a.minRate, p?.minRatePerHa != null ? '${trimNum(p!.minRatePerHa!)} ₼/ha' : '–'),
            ],
          ),
        ],
        // An account without the owner side can still have a tractor waiting.
        if (showTractors && acc.owner == null && (acc.tractorList ?? const []).isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text(a.tractors, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
          _TractorList(tractors: acc.tractorList!),
        ],
      ]),
    );
  }
}

extension on String {
  String ifEmpty(String v) => isEmpty ? v : this;
}

class _Side extends StatefulWidget {
  const _Side({
    required this.userId,
    required this.side,
    required this.title,
    required this.status,
    required this.rows,
    this.submittedAt,
    this.reason,
    this.photo,
    this.docs = const [],
    this.both = false,
    this.decidable = true,
    this.extra,
  });
  final int userId;
  final String side, title, status;
  final List<(IconData, String, String)> rows;
  final String? submittedAt, reason, photo;

  /// Private documents (kind, label), opened through a short-lived link.
  final List<(String, String)> docs;
  final bool both, decidable;

  /// Shown under the rows (the owner's tractors).
  final Widget? extra;
  @override
  State<_Side> createState() => _SideState();
}

class _SideState extends State<_Side> {
  bool _busy = false;

  Future<void> _decide(bool approve) async {
    final a = context.t.adminTractor;
    String? reason;
    if (!approve) {
      reason = await _askReason();
      if (reason == null || reason.trim().isEmpty || !mounted) return;
    }
    setState(() => _busy = true);
    try {
      await AdminApi.decideTractor(widget.userId, widget.side, approve: approve, reason: reason?.trim());
      queryClient.invalidate(const ['admin']);
      if (mounted) showToast(context, approve ? a.approve : a.reject);
    } catch (e) {
      if (mounted) showToast(context, adminErr(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openDoc(String kind) async {
    try {
      final url = await AdminApi.documentUrl(widget.userId, kind);
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) showToast(context, adminErr(context, e));
    }
  }

  Future<String?> _askReason() => askRejectReason(context);

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final a = t.adminTractor;
    final s = t.accountTypes;
    final w = widget;
    final (label, tone) = switch (w.status) {
      'approved' => (s.statusApproved, StatusTone.green),
      'rejected' => (s.statusRejected, StatusTone.red),
      'pending' => (s.statusPending, StatusTone.amber),
      _ => (s.statusNone, StatusTone.gray),
    };
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(border: Border.all(color: context.c.border), borderRadius: BorderRadius.circular(AppRadius.md)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: Text(w.title, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground))),
          AppBadge(label, tone: tone),
        ]),
        if (w.status == 'pending' && w.submittedAt != null) MutedText(t.admin.submitted(ago: relative(w.submittedAt))),
        const SizedBox(height: AppSpacing.xs),
        for (final (i, k, v) in w.rows) InfoRow(icon: i, label: k, value: v),
        ?w.extra,
        if (w.photo != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Pressable(
            onPressed: () => unawaited(launchUrl(Uri.parse(w.photo!), mode: LaunchMode.externalApplication)),
            semanticLabel: a.licence,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: Image.network(w.photo!, height: 160, fit: BoxFit.contain, errorBuilder: (_, _, _) => MutedText(a.licence)),
            ),
          ),
        ],
        if (w.docs.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
            for (final (kind, label) in w.docs)
              AppButton(label, icon: Ionicons.documentOutline, variant: ButtonVariant.outline, small: true, onPressed: () => _openDoc(kind)),
          ]),
        ],
        if (w.status == 'rejected' && (w.reason ?? '').isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(s.reason(reason: w.reason!), style: TextStyle(color: context.c.danger, fontSize: AppFont.sm)),
        ],
        if (w.status == 'pending' && w.decidable) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(children: [
            Expanded(
              child: AppButton(a.reject, variant: ButtonVariant.outline, icon: Ionicons.closeCircleOutline,
                  onPressed: _busy ? null : () => _decide(false)),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: AppButton(w.both ? a.approveBoth : a.approve,
                  icon: Ionicons.checkmarkCircle, loading: _busy, onPressed: _busy ? null : () => _decide(true)),
            ),
          ]),
        ],
      ]),
    );
  }
}

/// The owner's tractors as entered: photo, make and model, year, plate.
class _TractorList extends StatelessWidget {
  const _TractorList({required this.tractors});
  final List<TractorAccountTractor> tractors;
  @override
  Widget build(BuildContext context) {
    if (tractors.isEmpty) return const SizedBox.shrink();
    final c = context.c;
    final t = context.t;
    final muted = TextStyle(fontSize: AppFont.sm, color: c.muted);
    return Column(children: [
      for (final e in tractors)
        Container(
          margin: const EdgeInsets.only(top: AppSpacing.sm),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: c.surface2, borderRadius: BorderRadius.circular(AppRadius.sm)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Pressable(
              onPressed: e.photoUrl == null ? null : () => unawaited(launchUrl(Uri.parse(e.photoUrl!), mode: LaunchMode.externalApplication)),
              semanticLabel: e.name,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: e.photoUrl == null
                      ? ColoredBox(color: c.card, child: Icon(Icons.agriculture, color: c.muted))
                      : Image.network(e.photoUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => Icon(Icons.agriculture, color: c.muted)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  tractorLabel(e.name, e.make, e.model, e.horsepower),
                  style: TextStyle(fontWeight: FontWeight.w700, color: c.foreground),
                ),
                if (tractorLabel(e.name, e.make, e.model, e.horsepower) != e.name) Text(e.name, style: muted),
                if (e.year != null) Text('${e.year}', style: muted),
                if (e.plateNumber case final plate?) Text('${t.tractorForm.plate}: $plate', style: TextStyle(fontSize: AppFont.sm, color: c.foreground)),
                if (e.serialNumber case final sn? when sn != e.plateNumber)
                  Text('${t.auction.serialNumber}: $sn', style: TextStyle(fontSize: AppFont.sm, color: c.foreground)),
                if ((e.notes ?? '').isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(e.notes!, style: muted)),
              ]),
            ),
          ]),
          // The check runs the full width: status, texpasport, the decision.
          TractorReview(
            equipmentId: e.id,
            status: e.approvalStatus,
            reason: e.approvalReason,
            hasTexpasport: e.hasTexpasport ?? false,
            hasBack: e.hasTexpasportBack ?? false,
            isActive: e.isActive ?? true,
          ),
          ]),
        ),
    ]);
  }
}

/// One tractor's check: its status, the texpasport (a short-lived link), and
/// approve or reject while it waits.
class TractorReview extends StatefulWidget {
  const TractorReview({
    super.key,
    required this.equipmentId,
    required this.status,
    required this.hasTexpasport,
    this.hasBack = false,
    this.reason,
    this.isActive = true,
    this.trailing,
  });
  final int equipmentId;
  final String? status, reason;
  final bool hasTexpasport, hasBack, isActive;

  /// One more button beside the texpasport (the edit on the user screen).
  final Widget? trailing;
  @override
  State<TractorReview> createState() => _TractorReviewState();
}

class _TractorReviewState extends State<TractorReview> {
  bool _busy = false;

  Future<void> _decide(bool approve) async {
    final a = context.t.adminTractor;
    String? reason;
    if (!approve) {
      reason = await askRejectReason(context);
      if (reason == null || reason.trim().isEmpty || !mounted) return;
    }
    setState(() => _busy = true);
    try {
      await AdminApi.decideEquipment(widget.equipmentId, approve: approve, reason: reason?.trim());
      queryClient.invalidate(const ['admin']);
      if (mounted) showToast(context, approve ? a.approve : a.reject);
    } catch (e) {
      if (mounted) showToast(context, adminErr(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openTexpasport({bool back = false}) async {
    try {
      final url = await AdminApi.texpasportUrl(widget.equipmentId, back: back);
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) showToast(context, adminErr(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final a = t.adminTractor;
    final e = t.equipment;
    final w = widget;
    final (label, tone) = switch (w.status) {
      'approved' => (e.statusApproved, StatusTone.green),
      'rejected' => (e.statusRejected, StatusTone.red),
      _ => (e.statusPending, StatusTone.amber),
    };
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
          AppBadge(label, tone: tone),
          if (!w.isActive) AppBadge(a.inactive),
          if (!w.hasTexpasport) AppBadge(a.noTexpasport, tone: StatusTone.red),
          if (w.hasTexpasport && !w.hasBack) AppBadge(a.noTexpasportBack, tone: StatusTone.amber),
        ]),
        if (w.status == 'rejected' && (w.reason ?? '').isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(t.accountTypes.reason(reason: w.reason!), style: TextStyle(color: context.c.danger, fontSize: AppFont.sm)),
          ),
        if (w.hasTexpasport || w.trailing != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
            if (w.hasTexpasport)
              AppButton(a.texpasportFront, icon: Ionicons.documentOutline, variant: ButtonVariant.outline, small: true, onPressed: _openTexpasport),
            if (w.hasBack)
              AppButton(a.texpasportBack, icon: Ionicons.documentOutline, variant: ButtonVariant.outline, small: true, onPressed: () => _openTexpasport(back: true)),
            ?w.trailing,
          ]),
        ],
        if (w.status == 'pending') ...[
          const SizedBox(height: AppSpacing.sm),
          Row(children: [
            Expanded(
              child: AppButton(a.reject, variant: ButtonVariant.outline, small: true, icon: Ionicons.closeCircleOutline,
                  onPressed: _busy ? null : () => _decide(false)),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: AppButton(a.approve, small: true, icon: Ionicons.checkmarkCircle, loading: _busy, onPressed: _busy ? null : () => _decide(true)),
            ),
          ]),
        ],
      ]),
    );
  }
}

/// The reason sheet for a rejection the member sees (300 characters).
Future<String?> askRejectReason(BuildContext context) {
  final a = context.t.adminTractor;
  final c = TextEditingController();
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl + MediaQuery.viewInsetsOf(ctx).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(a.reject, style: ctx.tt.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: AppSpacing.md),
        AppField(label: a.rejectReason, placeholder: a.rejectPlaceholder, controller: c, minLines: 2, maxLines: 4, maxLength: 300),
        const SizedBox(height: AppSpacing.md),
        AppButton(a.reject, variant: ButtonVariant.danger, full: true, onPressed: () => Navigator.of(ctx).pop(c.text)),
      ]),
    ),
  );
}
