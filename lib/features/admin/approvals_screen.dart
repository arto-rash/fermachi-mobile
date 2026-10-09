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
import '../../widgets/dialogs.dart';
import '../../widgets/ui.dart';
import '../tractor/tractor_order_screen.dart';
import 'admin_common.dart';

class AdminApprovalsScreen extends StatelessWidget {
  const AdminApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.t.adminTractor;
    return Scaffold(
      appBar: AppBar(title: Text(a.approvalsTitle)),
      body: QueryBuilder<List<TractorAccount>>(
        queryKey: const ['admin', 'tractor-approvals'],
        fetch: AdminApi.tractorApprovals,
        builder: (context, q) {
          if (q.loading && q.data == null) return const LoadingView();
          if (q.error != null && q.data == null) return ErrorView(message: adminErr(context, q.error), onRetry: q.refetch);
          final items = q.data ?? const <TractorAccount>[];
          return RefreshIndicator(
            onRefresh: q.refetch,
            child: items.isEmpty
                ? ListView(children: [SizedBox(height: 360, child: EmptyState(icon: Ionicons.checkmarkDoneOutline, title: a.approvalsEmpty))])
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxl),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                    itemBuilder: (_, i) => TractorAccountCard(account: items[i]),
                  ),
          );
        },
      ),
    );
  }
}

/// One account's tractor side, with the decision for whatever is waiting.
class TractorAccountCard extends StatelessWidget {
  const TractorAccountCard({super.key, required this.account, this.linkUser = true});
  final TractorAccount account;
  final bool linkUser;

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
            docs: [if (!(acc.owner?.drivesSelf ?? false) && op.hasLicenceDocument) ('licence', a.licenceDocument)],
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
  });
  final int userId;
  final String side, title, status;
  final List<(IconData, String, String)> rows;
  final String? submittedAt, reason, photo;

  /// Private documents (kind, label), opened through a short-lived link.
  final List<(String, String)> docs;
  final bool both, decidable;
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

  Future<String?> _askReason() {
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
