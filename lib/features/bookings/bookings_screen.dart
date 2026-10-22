import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../app/shell.dart';
import '../../core/auth.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/role.dart';
import '../../core/theme/tokens.dart';
import '../../core/tour.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/ui.dart';
import '../../app/routes.dart';
import '../tractor/job_card.dart';

/// İşlərim: my tractor jobs, whichever side I'm on. The ones waiting on me
/// come first under "Sənin növbən"; one switch between active and past.
/// MARKET (disabled): marketplace orders no longer list here; an old one
/// still opens from its notification.
class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key});
  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

enum _Show { active, past }

class _BookingsScreenState extends ConsumerState<BookingsScreen> {
  _Show _show = _Show.active;

  static bool _isPast(Booking b) => const ['completed', 'cancelled'].contains(b.stage ?? b.status) && !(b.stage == 'completed' && b.hasMyReview != true);

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final k = t.kiss;
    final role = roleOf(ref.watch(authProvider).user);
    return TabScaffold(
      title: t.tabs.jobs,
      readingWidth: true,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
            child: TourTarget(
              id: 'bookings.filters',
              child: SegmentedPills<_Show>(
                options: [
                  (value: _Show.active, label: k.active, icon: null),
                  (value: _Show.past, label: k.past, icon: null),
                ],
                value: _show,
                onChanged: (v) => setState(() => _show = v),
              ),
            ),
          ),
          Expanded(
            child: QueryBuilder<TractorCatalog>(
              queryKey: const ['tractor-catalog'],
              fetch: TractorApi.catalog,
              builder: (context, cat) => InfiniteQueryBuilder<Booking>(
                queryKey: [...Qk.bookings(const {'kind': 'tractor_job'}), 'feed'],
                fetchPage: (page) => BookingApi.list({'page': page, 'kind': 'tractor_job'}),
                builder: (context, q) {
                  if (q.loading) return const LoadingView();
                  if (q.error != null) return ErrorView(message: q.errorMessage, onRetry: q.refetch);
                  final shown = [for (final b in q.items) if (_isPast(b) == (_show == _Show.past)) b];
                  // Money first (pay, confirm), a review after, as on the web.
                  bool review(Booking b) => b.stage == 'completed' && b.hasMyReview != true;
                  final mine = _show == _Show.active
                      ? [
                          for (final b in shown) if (isMyTurn(b, t) && !review(b)) b,
                          for (final b in shown) if (isMyTurn(b, t) && review(b)) b,
                        ]
                      : const <Booking>[];
                  final rest = [for (final b in shown) if (!mine.contains(b)) b];
                  if (q.hasMore && !q.loadingMore && shown.length < 8) {
                    WidgetsBinding.instance.addPostFrameCallback((_) => q.loadMore());
                  }
                  Widget card(Booking b) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: TractorJobCard(job: b, catalog: cat.data),
                      );
                  return RefreshIndicator(
                    color: context.c.primary,
                    onRefresh: q.refetch,
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (n) {
                        if (n.metrics.pixels > n.metrics.maxScrollExtent - 400) q.loadMore();
                        return false;
                      },
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, 96),
                        children: [
                          if (shown.isEmpty)
                            SizedBox(
                              height: 360,
                              child: EmptyState(
                                icon: Ionicons.clipboardOutline,
                                title: role == AppRole.farmer ? k.jobsEmptyFarmer : k.jobsEmpty,
                                action: role == AppRole.farmer && _show == _Show.active
                                    ? AppButton(k.orderCta, icon: Icons.agriculture, variant: ButtonVariant.accent,
                                        onPressed: () => context.push(Routes.tractorOrder))
                                    : null,
                              ),
                            ),
                          if (mine.isNotEmpty) ...[
                            _Label(k.yourTurn),
                            for (final b in mine) card(b),
                            if (rest.isNotEmpty) _Label(t.tabs.jobs),
                          ],
                          for (final b in rest) card(b),
                          InfiniteFooter(loading: q.loadingMore),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A big bold section heading, as on the web.
class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md, top: AppSpacing.sm),
        child: Text(text, style: displayStyle(size: 22, color: context.c.foreground)),
      );
}
