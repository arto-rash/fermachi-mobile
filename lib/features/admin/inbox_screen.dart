// The admin home: what is waiting (four queues with counts), then what was
// done. Numbers sit in one compact strip; everything else is a tap away.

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
import '../../widgets/ui.dart';
import 'admin_common.dart';

/// How many items of each queue the home shows (the API sends up to five).
const _shown = 3;

class AdminInboxScreen extends StatelessWidget {
  const AdminInboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return TabScaffold(
      title: t.admin.inbox.title,
      readingWidth: true,
      body: RefreshIndicator(
        onRefresh: () async => queryClient.invalidate(const ['admin']),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xxl),
          children: const [_Kpis(), SizedBox(height: AppSpacing.lg), _Queues(), SizedBox(height: AppSpacing.lg), _Recent()],
        ),
      ),
    );
  }
}

class _Kpis extends StatelessWidget {
  const _Kpis();
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return QueryBuilder<Json>(
      queryKey: const ['admin', 'stats'],
      fetch: AdminApi.stats,
      builder: (context, q) {
        final s = q.data ?? const <String, dynamic>{};
        int n(String block, String key) => J.int_(J.map(s[block])[key]);
        num m(String block, String key) => J.dbl(J.map(s[block])[key]);
        final tiles = [
          (t.admin.users, '${n('users', 'total')}'),
          (t.admin.bookings, '${n('bookings', 'total')}'),
          (t.admin.revenue, fmtCompactMoney(m('payments', 'completed_total'))),
          (t.admin.inEscrow, fmtCompactMoney(m('payments', 'pending_total'))),
        ];
        return LayoutBuilder(builder: (context, c) {
          final w = (c.maxWidth - AppSpacing.sm) / 2;
          return Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
            for (final (label, value) in tiles)
              SizedBox(
                width: w,
                child: AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    MutedText(label, maxLines: 1),
                    const SizedBox(height: 2),
                    Text(value, maxLines: 1, style: context.tt.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: context.c.primary)),
                  ]),
                ),
              ),
          ]);
        });
      },
    );
  }
}

class _Queues extends StatelessWidget {
  const _Queues();
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return QueryBuilder<AdminInbox>(
      queryKey: const ['admin', 'inbox', 'home'],
      fetch: AdminApi.inbox,
      refetchInterval: const Duration(seconds: 60),
      builder: (context, q) {
        final ib = q.data;
        if (ib == null) {
          return q.loading ? const SizedBox(height: 200, child: LoadingView()) : ErrorView(message: adminErr(context, q.error), onRetry: q.refetch);
        }
        final c = ib.counts;
        // ignore: unused_local_variable
        final listing = (
          icon: Ionicons.shieldCheckmarkOutline,
          title: t.admin.inbox.listings,
          count: c.listingsPending,
          open: () => context.go(Routes.adminListings),
          rows: [
            for (final l in ib.listings)
              _Row(
                lead: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: ListingPhoto(type: l.type, categoryPath: l.categoryPath, photoUrl: l.photoUrl, width: 44, height: 44),
                ),
                title: l.title,
                sub: [l.provider?.name, t.admin.submitted(ago: relative(l.submittedAt ?? l.createdAt))].whereType<String>().join(' · '),
                onPressed: () => context.push(Routes.adminListing(l.id)),
              ),
          ],
        );
        final support = (
          icon: Ionicons.chatbubblesOutline,
          title: t.admin.inbox.support,
          count: c.supportAwaiting,
          open: () => context.go(Routes.adminSupport),
          rows: [
            for (final th in ib.support)
              _Row(
                lead: Avatar(name: th.user?.name, uri: th.user?.avatarUrl, size: 44),
                title: th.user?.name ?? '–',
                sub: [th.latestMessage?.body, relative(th.lastMessageAt)].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
                onPressed: () => context.push(Routes.adminSupportThread(th.id)),
              ),
          ],
        );
        final bookings = (
          icon: Ionicons.receiptOutline,
          title: t.admin.inbox.bookings,
          count: c.bookingsAttention,
          open: () => context.go(Routes.adminLookup(tab: 'bookings', attention: true)),
          rows: [
            for (final b in ib.bookings)
              _Row(
                lead: Avatar(name: b.customer?.name, uri: b.customer?.avatarUrl, size: 44),
                title: '${b.reference} · ${b.customer?.name ?? ''}',
                sub: b.listing?.title ?? '',
                chip: t.admin.attentionBooking[b.attentionReason ?? ''],
                onPressed: () => context.push(Routes.adminBooking(b.id)),
              ),
          ],
        );
        // HƏRRAC (disabled): the auction queue.
        // final auctions = (
        //   icon: Icons.gavel,
        //   title: t.admin.inbox.auctions,
        //   count: c.auctionsAttention,
        //   open: null,
        //   rows: [
        //     for (final a in ib.auctions)
        //       _Row(
        //         lead: ClipRRect(
        //           borderRadius: BorderRadius.circular(AppRadius.sm),
        //           child: ListingPhoto(type: 'goods', categoryPath: a.listing?.categoryPath, photoUrl: a.listing?.photoUrl, width: 44, height: 44),
        //         ),
        //         title: a.listing?.title ?? '#${a.id}',
        //         sub: a.listing?.provider?.name ?? '',
        //         chip: t.admin.attentionAuction[a.attentionReason ?? ''],
        //         onPressed: () => context.push(Routes.auction(a.id)),
        //       ),
        //     for (final e in ib.sales)
        //       _Row(
        //         lead: Avatar(name: e.title, size: 44),
        //         title: e.title,
        //         sub: '${t.admin.inbox.sale} · ${relative(e.startsAt)}',
        //         chip: t.admin.attentionAuction['sale_unpublished'],
        //         onPressed: () => context.push(Routes.sale(e.slug)),
        //       ),
        //   ],
        // );
        final approvals = (
          icon: Icons.agriculture,
          title: t.admin.inbox.approvals,
          count: c.approvalsPending ?? 0,
          open: () => context.push(Routes.adminApprovals),
          rows: [
            for (final acc in ib.approvals)
              _Row(
                lead: Avatar(name: acc.user.name, uri: acc.user.avatarUrl, size: 44),
                title: acc.user.name,
                sub: [
                  if (acc.owner?.status == 'pending') t.adminTractor.owner,
                  if (acc.operator?.status == 'pending') t.adminTractor.operator,
                ].join(' · '),
                onPressed: () => context.push(Routes.adminUser(acc.user.id)),
              ),
          ],
        );
        // Busiest first, so the work leads.
        // MARKET (disabled): the listing queue (`listing`) is off with the marketplace.
        final queues = [support, bookings, approvals /* HƏRRAC (disabled): , auctions */]..sort((a, b) => (b.count > 0 ? 1 : 0) - (a.count > 0 ? 1 : 0));

        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (c.total == 0)
            Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(color: context.c.primarySoft, borderRadius: BorderRadius.circular(AppRadius.lg)),
              child: Row(children: [
                Icon(Ionicons.checkmarkCircle, color: context.c.primary),
                const SizedBox(width: AppSpacing.sm),
                Text(t.admin.inbox.allClear, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.primary)),
              ]),
            ),
          for (final qu in queues) ...[
            AppCard(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.md),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                QueueHeader(icon: qu.icon, title: qu.title, count: qu.count.toInt(), onPressed: qu.open),
                if (qu.rows.isEmpty)
                  Padding(padding: const EdgeInsets.only(top: AppSpacing.xs), child: MutedText(t.admin.inbox.nothing))
                else
                  for (final r in qu.rows.take(_shown)) r,
              ]),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ]);
      },
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.lead, required this.title, required this.sub, required this.onPressed, this.chip});
  final Widget lead;
  final String title, sub;
  final String? chip;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Pressable(
        onPressed: onPressed,
        semanticLabel: title,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(children: [
            lead,
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w600, color: context.c.foreground)),
                if (sub.isNotEmpty) MutedText(sub, maxLines: 1),
                if (chip != null) ...[const SizedBox(height: 4), ReasonChip(chip!)],
              ]),
            ),
          ]),
        ),
      );
}

class _Recent extends StatelessWidget {
  const _Recent();
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return QueryBuilder<ApiPage<AdminActivity>>(
      queryKey: const ['admin', 'activity', 'home'],
      // Support replies are the noisiest action; the feed is about decisions.
      fetch: () => AdminApi.activityPage(1, exclude: 'support.replied', perPage: 8),
      builder: (context, q) {
        final items = q.data?.data ?? const <AdminActivity>[];
        return AppCard(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.md),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Pressable(
              onPressed: () => context.push(Routes.adminActivity),
              semanticLabel: t.admin.inbox.recent,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Row(children: [
                  Expanded(child: Text(t.admin.inbox.recent, style: context.tt.titleSmall?.copyWith(fontWeight: FontWeight.w700))),
                  Text(t.admin.inbox.seeAll, style: TextStyle(color: context.c.primary, fontWeight: FontWeight.w600)),
                  Icon(Ionicons.chevronForward, size: 16, color: context.c.muted),
                ]),
              ),
            ),
            if (items.isEmpty)
              MutedText(t.admin.inbox.noActivity)
            else
              for (final a in items) Padding(padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm), child: ActivityRow(a: a)),
          ]),
        );
      },
    );
  }
}
