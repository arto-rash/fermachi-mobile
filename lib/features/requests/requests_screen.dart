// Open requests nearby (or all) that a provider can claim.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/api/api_error.dart';
import '../../core/auth.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/cards.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/chips.dart';
import '../../widgets/ui.dart';
import '../../app/routes.dart';

const _radii = [25, 50, 100, 200];

String _num(num n) => n == n.roundToDouble() ? n.round().toString() : n.toString();

class RequestsScreen extends ConsumerStatefulWidget {
  const RequestsScreen({super.key});
  @override
  ConsumerState<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends ConsumerState<RequestsScreen> {
  // Default: ALL open requests. "Near me" filters by the home coordinates.
  bool _nearMe = false;
  int _radiusKm = 50;
  int? _categoryId;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final user = ref.watch(authProvider).user;
    final homeLat = user?.homeLat, homeLng = user?.homeLng;
    final hasHome = homeLat != null && homeLng != null;
    final Map<String, Object?> params = {
      if (_nearMe && hasHome) ...{'lat': homeLat, 'lng': homeLng, 'radius_km': _radiusKm},
      // Requests are filed under a top-level category, matched exactly.
      'category_id': _categoryId,
      'per_page': 30,
    };

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(_nearMe ? t.requests.nearbyRequests : t.requests.allRequests),
        MutedText(_nearMe ? t.requests.subtitle : t.requests.allRequestsHint),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            const Icon(Ionicons.navigateOutline, size: 16, color: AppColors.muted),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                t.requests.nearMe,
                style: const TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w600, color: AppColors.foreground),
              ),
            ),
            Switch.adaptive(value: _nearMe, activeTrackColor: AppColors.primary, onChanged: hasHome ? (v) => setState(() => _nearMe = v) : null),
          ],
        ),
        if (!hasHome) MutedText(t.requests.needHomeLocation),
        if (_nearMe && hasHome)
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${t.requests.radius}:',
                style: const TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w600, color: AppColors.muted),
              ),
              for (final r in _radii)
                Pressable(
                  onPressed: () => setState(() => _radiusKm = r),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                    decoration: BoxDecoration(
                      color: r == _radiusKm ? AppColors.primary : AppColors.card,
                      border: Border.all(color: r == _radiusKm ? AppColors.primary : AppColors.border),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      '$r ${t.common.km}',
                      style: TextStyle(color: r == _radiusKm ? Colors.white : AppColors.foreground, fontWeight: FontWeight.w600, fontSize: AppFont.sm),
                    ),
                  ),
                ),
            ],
          ),
        const SizedBox(height: AppSpacing.sm),
        QueryBuilder<List<Category>>(
          queryKey: Qk.categories(),
          fetch: () => CatalogApi.categories(),
          staleTime: const Duration(minutes: 10),
          builder: (context, cq) {
            final roots = cq.data ?? const <Category>[];
            if (roots.isEmpty) return const SizedBox.shrink();
            return SizedBox(
              height: MediaQuery.textScalerOf(context).scale(48), // pills' 48dp touch area
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  Pill(t.common.all, small: true, active: _categoryId == null, onPressed: () => setState(() => _categoryId = null)),
                  for (final c in roots) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Pill(categoryName(c.name, c.slug), small: true, active: _categoryId == c.id, onPressed: () => setState(() => _categoryId = c.id)),
                  ],
                ],
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: Text(t.nav.requests)),
      body: QueryBuilder<List<Equipment>>(
        queryKey: Qk.equipment,
        fetch: EquipmentApi.list,
        builder: (context, equipment) => InfiniteQueryBuilder<Booking>(
          queryKey: [...Qk.openRequests(params), 'feed'],
          fetchPage: (page) => RequestApi.openRequests({...params, 'page': page}),
          builder: (context, q) {
            if (q.loading) return const LoadingView();
            if (q.error != null) return ErrorView(message: q.errorMessage, onRetry: q.refetch);
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: q.refetch,
              child: NotificationListener<ScrollNotification>(
                onNotification: (n) {
                  if (n.metrics.pixels > n.metrics.maxScrollExtent - 400) q.loadMore();
                  return false;
                },
                // Built lazily: row 0 is the header, the last the load-more footer.
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: q.items.length + 2,
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          header,
                          if (q.items.isEmpty)
                            SizedBox(
                              height: 360,
                              child: EmptyState(icon: Ionicons.megaphoneOutline, title: t.requests.noRequests, message: t.requests.noRequestsHint),
                            ),
                        ],
                      );
                    }
                    if (i == q.items.length + 1) return InfiniteFooter(loading: q.loadingMore);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: _RequestCard(request: q.items[i - 1], equipment: equipment.data),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RequestCard extends StatefulWidget {
  const _RequestCard({required this.request, required this.equipment});
  final Booking request;
  final List<Equipment>? equipment;
  @override
  State<_RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<_RequestCard> {
  bool _claiming = false;

  Future<void> _claim() async {
    final t = context.t;
    setState(() => _claiming = true);
    try {
      final booking = await BookingApi.claim(widget.request.id);
      queryClient.invalidate(const ['open-requests']);
      queryClient.invalidate(const ['bookings']);
      queryClient.invalidate(const ['conversations']);
      if (mounted) unawaited(context.push(Routes.booking(booking.id)));
    } catch (e) {
      if (mounted) unawaited(showAlert(context, t.requests.couldNotClaim, e is ApiError ? e.message : t.common.error));
    } finally {
      if (mounted) setState(() => _claiming = false);
    }
  }

  /// Only owners of matching equipment can take this job (the backend enforces
  /// it too). Goods orders need no equipment; optimistic until the list loads.
  bool get _capable {
    final cat = widget.request.category, list = widget.equipment;
    if (cat == null || cat.type == 'goods' || list == null) return true;
    return cat.type == 'service' ? list.any((e) => e.functionIds.contains(cat.id)) : list.any((e) => e.categoryId == cat.id);
  }

  Widget _meta(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(
      children: [
        Icon(icon, size: 12, color: AppColors.muted),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: AppFont.sm, color: AppColors.muted),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final b = widget.request;
    final catName = categoryName(b.category?.name, b.category?.slug);
    final title = catName.isNotEmpty ? catName : (b.kind == 'order' ? t.booking.order : t.booking.booking);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '#${b.reference}',
                  style: const TextStyle(fontSize: AppFont.sm, color: AppColors.muted, fontWeight: FontWeight.w600),
                ),
              ),
              StatusBadge(status: b.status),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            title,
            style: const TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w700, color: AppColors.foreground),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (b.distanceKm != null) _meta(Ionicons.locationOutline, '${b.distanceKm!.toStringAsFixed(1)} ${t.listing.kmAway}'),
          if (b.quantity != null)
            _meta(Ionicons.cubeOutline, '${t.booking.quantity} ${_num(b.quantity!)}')
          else
            _meta(Ionicons.calendarOutline, fmtDateTime(b.scheduledFor)),
          if (b.estimatedHectares != null) _meta(Ionicons.resizeOutline, '${_num(b.estimatedHectares!)} ${t.common.ha}'),
          if (b.notes != null && b.notes!.isNotEmpty)
            Text(
              b.notes!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: AppFont.base, color: AppColors.muted),
            ),
          if (b.customer != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                const Icon(Ionicons.personCircleOutline, size: 18, color: AppColors.muted),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  b.customer!.name,
                  style: const TextStyle(fontSize: AppFont.sm, color: AppColors.foreground),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          if (_capable)
            AppButton(t.requests.claim, icon: Ionicons.handLeftOutline, full: true, loading: _claiming, onPressed: _claim)
          else ...[
            MutedText(t.equipment.requiresType(type: title)),
            const SizedBox(height: 6),
            AppButton(
              t.equipment.addToClaim(type: title),
              icon: Ionicons.constructOutline,
              variant: ButtonVariant.outline,
              full: true,
              onPressed: () => context.push(Routes.newEquipment),
            ),
          ],
        ],
      ),
    );
  }
}
