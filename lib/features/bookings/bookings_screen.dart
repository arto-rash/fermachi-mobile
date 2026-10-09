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
import '../../widgets/chips.dart';
import '../../widgets/ui.dart';
import '../../core/tour.dart';
import '../../app/routes.dart';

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
  // Owners and operators also see whose side a job is on.
  String _role = 'all';

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final user = ref.watch(authProvider).user;
    final me = user?.id;
    final j = t.tractorJob;
    final roles = <(String, String)>[
      ('all', j.roleAll),
      ('customer', j.roleMine),
      if (user?.isTractorOwner == true) ('provider', j.roleOwner),
      if (user?.isOperator == true) ('operator', j.roleOperator),
    ];
    String label(String k) => switch (k) {
      'active' => t.bookings.active,
      'completed' => t.bookings.completed,
      'cancelled' => t.bookings.cancelled,
      _ => t.common.all,
    };
    return TabScaffold(
      title: t.tabs.orders,
      readingWidth: true,
      floating: Fab(onPressed: () => context.push(Routes.book()), semanticLabel: t.home.placeAnOrder),
      body: Column(
        children: [
          // Open requests near you: the work feed one tap away.
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
            child: TourTarget(
              id: 'bookings.requests',
              child: Pressable(
              onPressed: () => context.push(Routes.requests),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: AppSpacing.md),
                decoration: BoxDecoration(color: context.c.primarySoft, borderRadius: BorderRadius.circular(AppRadius.md)),
                child: Row(
                  children: [
                    Icon(Ionicons.megaphoneOutline, size: 18, color: context.c.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        t.requests.title,
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: AppFont.sm, color: context.c.primary),
                      ),
                    ),
                    Icon(Ionicons.chevronForward, size: 16, color: context.c.primary),
                  ],
                ),
              ),
            ),
            ),
          ),
          TourTarget(
            id: 'bookings.filters',
            child: SizedBox(
              height: MediaQuery.textScalerOf(context).scale(48) + AppSpacing.xs * 2, // pills' 48dp touch area
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
                children: [
                  for (final f in _filters)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: Pill(label(f.$1), active: _status == f.$1, onPressed: () => setState(() => _status = f.$1)),
                    ),
                ],
              ),
            ),
          ),
          if (roles.length > 2)
            SizedBox(
              height: MediaQuery.textScalerOf(context).scale(48) + AppSpacing.xs * 2,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
                children: [
                  for (final r in roles)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: Pill(r.$2, small: true, active: _role == r.$1, onPressed: () => setState(() => _role = r.$1)),
                    ),
                ],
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
                // Tractor jobs say which side I'm on (an operator is neither customer nor owner).
                bool asCustomer(Booking b) => b.myRole != null ? b.myRole == 'customer' : b.provider?.id != me;
                bool roleMatch(Booking b) => switch (_role) {
                      'customer' => asCustomer(b),
                      'provider' => b.provider?.id == me,
                      'operator' => b.operator?.id == me,
                      _ => true,
                    };
                final items = [
                  for (final (i, b) in q.items.indexed)
                    if ((statuses == null || statuses.contains(b.status)) && roleMatch(b))
                      (b: b, i: i, act: bookingHint(b, asCustomer: asCustomer(b), t: t)?.act ?? false),
                ]..sort((x, y) => x.act == y.act ? x.i - y.i : (x.act ? -1 : 1));
                // Client-side filtering can leave too few rows to scroll: keep
                // pulling pages until the screen is filled.
                if (q.hasMore && !q.loadingMore && items.length < 8) {
                  WidgetsBinding.instance.addPostFrameCallback((_) => q.loadMore());
                }
                return RefreshIndicator(
                  color: context.c.primary,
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
                                        action: AppButton(t.home.placeAnOrder, icon: Ionicons.add, onPressed: () => context.push(Routes.book())),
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
                              return BookingCard(booking: b, asCustomer: asCustomer(b), onPressed: () => context.push(Routes.booking(b.id)));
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
