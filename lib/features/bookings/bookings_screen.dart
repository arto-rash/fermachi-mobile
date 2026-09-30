import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../app/shell.dart';
import '../../core/auth.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/cards.dart';
import '../../widgets/ui.dart';
import '../../core/tour.dart';

const _filters = <(String, List<String>?)>[
  ('active', ['pending', 'accepted', 'in_progress', 'scheduled']),
  ('completed', ['completed']),
  ('cancelled', ['cancelled', 'declined']),
  ('all', null),
];

/// Orders: status chips, and the orders that need MY action float to the
/// top.
class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key});
  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends ConsumerState<BookingsScreen> {
  String _status = 'active';

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final me = ref.watch(authProvider).user?.id;
    String label(String k) => switch (k) {
      'active' => t.bookings.active,
      'completed' => t.bookings.completed,
      'cancelled' => t.bookings.cancelled,
      _ => t.common.all,
    };
    return TabScaffold(
      title: t.tabs.orders,
      floating: Fab(onPressed: () => context.push('/book'), semanticLabel: t.home.placeAnOrder),
      body: Column(
        children: [
          // Open requests near you: the work feed one tap away.
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
            child: TourTarget(
              id: 'bookings.requests',
              child: Pressable(
              onPressed: () => context.push('/requests'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: AppSpacing.md),
                decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(AppRadius.md)),
                child: Row(
                  children: [
                    const Icon(Ionicons.megaphoneOutline, size: 18, color: AppColors.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        t.requests.title,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: AppFont.sm, color: AppColors.primary),
                      ),
                    ),
                    const Icon(Ionicons.chevronForward, size: 16, color: AppColors.primary),
                  ],
                ),
              ),
            ),
            ),
          ),
          TourTarget(
            id: 'bookings.filters',
            child: SizedBox(
              height: 36 + AppSpacing.md * 2,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                children: [
                  for (final f in _filters)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: Pressable(
                        onPressed: () => setState(() => _status = f.$1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 14),
                          decoration: BoxDecoration(
                            color: _status == f.$1 ? AppColors.primary : AppColors.card,
                            border: Border.all(color: _status == f.$1 ? AppColors.primary : AppColors.border),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            label(f.$1),
                            style: TextStyle(
                              color: _status == f.$1 ? Colors.white : AppColors.foreground,
                              fontWeight: FontWeight.w600,
                              fontSize: AppFont.sm,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: InfiniteQueryBuilder<Booking>(
              queryKey: [...Qk.bookings(const {}), 'feed'],
              fetchPage: (page) => BookingApi.list({'page': page}),
              builder: (context, q) {
                if (q.loading) return const LoadingView();
                if (q.error != null) return ErrorView(message: q.errorMessage, onRetry: q.refetch);
                final statuses = _filters.firstWhere((f) => f.$1 == _status).$2;
                bool asCustomer(Booking b) => b.provider?.id != me;
                final items = [
                  for (final (i, b) in q.items.indexed)
                    if (statuses == null || statuses.contains(b.status))
                      (b: b, i: i, act: bookingHint(b, asCustomer: asCustomer(b), t: t)?.act ?? false),
                ]..sort((x, y) => x.act == y.act ? x.i - y.i : (x.act ? -1 : 1));
                // Client-side filtering can leave too few rows to scroll: keep
                // pulling pages until the screen is filled.
                if (q.hasMore && !q.loadingMore && items.length < 8) {
                  WidgetsBinding.instance.addPostFrameCallback((_) => q.loadMore());
                }
                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: q.refetch,
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (n) {
                      if (n.metrics.pixels > n.metrics.maxScrollExtent - 400) q.loadMore();
                      return false;
                    },
                    child: items.isEmpty
                        ? ListView(
                            children: [
                              SizedBox(
                                height: 360,
                                child: q.items.isEmpty
                                    ? EmptyState(
                                        icon: Ionicons.receiptOutline,
                                        title: t.bookings.nothingHereYet,
                                        message: t.bookings.ordersWillAppear,
                                        action: AppButton(t.home.placeAnOrder, icon: Ionicons.add, onPressed: () => context.push('/book')),
                                      )
                                    : EmptyState(icon: Ionicons.funnelOutline, title: t.bookings.noneForFilter),
                              ),
                            ],
                          )
                        : ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, 96),
                            itemCount: items.length + 1,
                            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                            itemBuilder: (context, i) {
                              if (i == items.length) return InfiniteFooter(loading: q.loadingMore);
                              final b = items[i].b;
                              return BookingCard(booking: b, asCustomer: asCustomer(b), onPressed: () => context.push('/booking/${b.id}'));
                            },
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
