import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../app/shell.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/cards.dart';
import '../../widgets/ui.dart';
import '../../app/routes.dart';

class FarmsScreen extends StatelessWidget {
  const FarmsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return TabScaffold(
      title: t.tabs.farms,
      floating: Fab(onPressed: () => context.push(Routes.newFarm), semanticLabel: t.farms.addAFarm),
      body: InfiniteQueryBuilder<Farm>(
        queryKey: [...Qk.farms, 'feed'],
        fetchPage: FarmApi.page,
        builder: (context, q) {
          if (q.loading) return const LoadingView();
          if (q.error != null) return ErrorView(message: q.errorMessage, onRetry: q.refetch);
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: q.refetch,
            child: q.items.isEmpty
                ? ListView(children: [
                    SizedBox(
                      height: 420,
                      child: EmptyState(
                        icon: Ionicons.mapOutline,
                        title: t.farms.noFarmsYet,
                        message: t.farms.addPlots,
                        action: AppButton(t.farms.addAFarm, icon: Ionicons.add, onPressed: () => context.push(Routes.newFarm)),
                      ),
                    ),
                  ])
                : NotificationListener<ScrollNotification>(
                    onNotification: (n) {
                      if (n.metrics.pixels > n.metrics.maxScrollExtent - 400) q.loadMore();
                      return false;
                    },
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 96),
                      itemCount: q.items.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, i) {
                        if (i == q.items.length) return InfiniteFooter(loading: q.loadingMore);
                        final f = q.items[i];
                        return FarmCard(farm: f, onPressed: () => context.push(Routes.farm(f.id)), onEdit: () => context.push(Routes.farm(f.id)));
                      },
                    ),
                  ),
          );
        },
      ),
    );
  }
}
