import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/ui.dart';
import '../../app/routes.dart';
import '../tractor/account_types_card.dart' show BecomeOwnerCard;

class EquipmentListScreen extends StatelessWidget {
  const EquipmentListScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.equipment.navTitle)),
      body: Stack(
        children: [
          InfiniteQueryBuilder<Equipment>(
            queryKey: [...Qk.equipment, 'feed'],
            fetchPage: EquipmentApi.page,
            builder: (context, q) {
              if (q.loading) return const LoadingView();
              if (q.error != null) return ErrorView(message: q.errorMessage, onRetry: q.refetch);
              return RefreshIndicator(
                color: context.c.primary,
                onRefresh: q.refetch,
                child: NotificationListener<ScrollNotification>(
                  onNotification: (n) {
                    if (n.metrics.pixels > n.metrics.maxScrollExtent - 400) q.loadMore();
                    return false;
                  },
                  // Built lazily: row 0 is the header, the last the load-more footer.
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 96),
                    itemCount: q.items.length + 2,
                    itemBuilder: (context, i) {
                      if (i == 0) {
                        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          // Only owners see jobs: a farmer's or driver's tractors match nothing.
                          const BecomeOwnerCard(),
                          MutedText(t.equipment.subtitle),
                          const SizedBox(height: AppSpacing.md),
                          if (q.items.isEmpty)
                            SizedBox(
                              height: 420,
                              child: EmptyState(
                                icon: Ionicons.constructOutline,
                                title: t.equipment.empty,
                                message: t.equipment.emptyHint,
                                action: AppButton(t.equipment.addFirst, icon: Ionicons.add, onPressed: () => context.push(Routes.newEquipment)),
                              ),
                            ),
                        ]);
                      }
                      if (i == q.items.length + 1) return InfiniteFooter(loading: q.loadingMore);
                      final e = q.items[i - 1];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: _EquipmentCard(item: e, onPressed: () => context.push(Routes.equipmentItem(e.id))),
                      );
                    },
                  ),
                ),
              );
            },
          ),
          Fab(onPressed: () => context.push(Routes.newEquipment), semanticLabel: t.equipment.addFirst),
        ],
      ),
    );
  }
}

class _EquipmentCard extends StatelessWidget {
  const _EquipmentCard({required this.item, required this.onPressed});
  final Equipment item;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Pressable(
      onPressed: onPressed,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Ionicons.constructOutline, size: 18, color: context.c.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w700, color: context.c.foreground),
                  ),
                ),
                Icon(Ionicons.chevronForward, size: 18, color: context.c.mutedSoft),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AppBadge(item.typeName, tone: StatusTone.green),
                if (item.functions.isNotEmpty) MutedText(t.equipment.functionsCount(count: item.functions.length)),
              ],
            ),
            if (item.serialNumber != null) ...[const SizedBox(height: AppSpacing.sm), MutedText('#${item.serialNumber}')],
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Icon(Ionicons.navigateCircleOutline, size: 13, color: context.c.muted),
                const SizedBox(width: 4),
                Expanded(child: MutedText('${t.equipment.trackingLabel}: ${t.equipment.trackingComingSoon}')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
