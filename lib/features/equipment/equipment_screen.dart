import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/header_actions.dart';
import '../../widgets/ui.dart';
import '../../app/routes.dart';
import '../tractor/account_types_card.dart' show BecomeOwnerCard;

class EquipmentListScreen extends StatelessWidget {
  const EquipmentListScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.kiss.myTractors), actions: tabHeaderActions()),
      body: InfiniteQueryBuilder<Equipment>(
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
                          // A labelled add button, as on the web.
                          if (q.items.isNotEmpty) ...[
                            Align(
                              alignment: Alignment.centerRight,
                              child: AppButton(t.kiss.addTractor, icon: Ionicons.add, onPressed: () => context.push(Routes.newEquipment)),
                            ),
                            const SizedBox(height: AppSpacing.md),
                          ],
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
                AppButton(t.equipment.edit, small: true, variant: ButtonVariant.outline, onPressed: onPressed),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AppBadge(item.typeName, tone: StatusTone.green),
                // The admin's check of a tractor.
                if (item.typeSlug == 'tractor' && item.approvalStatus == 'pending') AppBadge(t.equipment.statusPending, tone: StatusTone.amber),
                if (item.typeSlug == 'tractor' && item.approvalStatus == 'rejected') AppBadge(t.equipment.statusRejected, tone: StatusTone.red),
                if (item.serialNumber != null) MutedText('#${item.serialNumber}'),
              ],
            ),
            if (item.typeSlug == 'tractor' && item.approvalStatus == 'rejected' && (item.approvalReason ?? '').isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(t.accountTypes.reason(reason: item.approvalReason!), style: TextStyle(fontSize: AppFont.sm, color: context.c.danger)),
            ],
            // Older tractors without one wait until the owner adds it.
            if (item.typeSlug == 'tractor' && item.hasTexpasport == false) ...[
              const SizedBox(height: AppSpacing.xs),
              TextLink(t.equipment.addTexpasport, onPressed: onPressed),
            ],
            // The works it does, by name (what owners check at a glance).
            if (item.functions.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                item.functions.map((f) => categoryName(f.name, f.slug)).join(', '),
                style: TextStyle(fontSize: AppFont.sm, color: context.c.foreground),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
