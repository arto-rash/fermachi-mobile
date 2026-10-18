import 'package:flutter/material.dart';
import 'package:fermachi/core/tour.dart';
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
import '../../app/layout.dart';
import '../bookings/work_header.dart';

/// İşlərim, listings half: the member's own listings, laid out exactly like the marketplace grid,
/// plus owner-only status/moderation badges.
class MyListingsScreen extends StatelessWidget {
  const MyListingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return TabScaffold(
      title: t.tabs.jobs,
      floating: TourTarget(
        id: 'listings.add',
        child: Fab(onPressed: () => context.push(Routes.newListing()), semanticLabel: t.home.postListing),
      ),
      body: Column(
        children: [
          const WorkHeader(current: WorkTab.listings),
          Expanded(
            child: InfiniteQueryBuilder<Listing>(
        queryKey: [...Qk.providerListings, 'feed'],
        fetchPage: ProviderApi.list,
        builder: (context, q) {
          if (q.loading) return const LoadingView();
          if (q.error != null) return ErrorView(message: q.errorMessage, onRetry: q.refetch);
          final items = q.items;
          return RefreshIndicator(
            color: context.c.primary,
            onRefresh: q.refetch,
            child: items.isEmpty
                ? ListView(
                    children: [
                      SizedBox(
                        height: 420,
                        child: EmptyState(
                          icon: Ionicons.pricetagsOutline,
                          title: t.myListings.noListingsYet,
                          message: t.myListings.listSomething,
                          action: AppButton(t.home.postListing, icon: Ionicons.add, onPressed: () => context.push(Routes.newListing())),
                        ),
                      ),
                    ],
                  )
                // Paged like the marketplace: the next 20 load near the end.
                : NotificationListener<ScrollNotification>(
                    onNotification: (n) {
                      if (n.metrics.pixels > n.metrics.maxScrollExtent - 600) q.loadMore();
                      return false;
                    },
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
                          sliver: SliverLayoutBuilder(
                            // Two columns on a phone; as many ~240px cards as fit on a tablet.
                            builder: (context, box) => SliverGrid(
                              gridDelegate: cardGrid(
                                box.crossAxisExtent,
                                spacing: AppSpacing.md,
                                extentFor: (double w) => listingCardExtent(w, MediaQuery.textScalerOf(context)),
                              ),
                              delegate: SliverChildBuilderDelegate(
                                (context, i) =>
                                    ListingGridCard(listing: items[i], ownerBadges: true, onPressed: () => context.push(Routes.myListing(items[i].id))),
                                childCount: items.length,
                              ),
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(child: InfiniteFooter(loading: q.loadingMore)),
                        const SliverToBoxAdapter(child: SizedBox(height: 96)),
                      ],
                    ),
                  ),
          );
        },
            ),
          ),
        ],
      ),
    );
  }
}
