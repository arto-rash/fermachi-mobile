// The marketplace browser — port of components/MarketBrowser.tsx: search,
// shelf chips, near-me (the phone's current location), the drill-down
// category filter and the infinite 2-column grid. Filters ride in the list
// header so everything scrolls as one.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/auth.dart';
import '../../core/format.dart';
import '../../core/geo.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/storage.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/catalog.dart';
import '../../data/models.g.dart';
import '../../widgets/cards.dart';
import '../../widgets/category_picker.dart';
import '../../widgets/ui.dart';
import '../../core/tour.dart';

const double _nearMeKm = 50;

Segment? segmentFromParam(String? type) => switch (type) {
  'rental' || 'machinery' => Segment.machinery,
  'service' || 'services' => Segment.services,
  'goods' || 'supplies' => Segment.supplies,
  _ => null,
};

class MarketBrowser extends ConsumerStatefulWidget {
  const MarketBrowser({super.key, this.headerTop, this.initialSegment});
  final Widget? headerTop;

  /// Deep links (?type=rental) land on an already-filtered shelf.
  final Segment? initialSegment;

  @override
  ConsumerState<MarketBrowser> createState() => _MarketBrowserState();
}

class _MarketBrowserState extends ConsumerState<MarketBrowser> {
  Segment? _segment;
  int? _categoryId;
  final _search = TextEditingController();
  String _q = '';

  bool _nearMe = false, _locating = false, _locateNote = false;
  double? _lat, _lng;
  int _locateId = 0;

  @override
  void initState() {
    super.initState();
    _segment = widget.initialSegment;
    _restoreNearMe();
  }

  @override
  void didUpdateWidget(covariant MarketBrowser old) {
    super.didUpdateWidget(old);
    if (widget.initialSegment != null && widget.initialSegment != old.initialSegment) {
      setState(() {
        _segment = widget.initialSegment;
        _categoryId = null;
      });
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Back on automatically for someone who allowed location and last left
  /// the filter on. Only checks the permission — never prompts.
  Future<void> _restoreNearMe() async {
    final choice = await SecureStore.instance.get(StoreKeys.nearMe);
    if (choice == '1' && await hasLocationPermission()) _enableNearMe(silent: true);
  }

  Future<void> _enableNearMe({required bool silent}) async {
    final id = ++_locateId;
    setState(() {
      _locating = true;
      _locateNote = false;
    });
    final loc = await getCurrentLocation();
    if (!mounted || id != _locateId) return; // turned off meanwhile
    final user = ref.read(authProvider).user;
    setState(() => _locating = false);
    if (loc.fromDevice) {
      setState(() {
        _lat = loc.lat;
        _lng = loc.lng;
        _nearMe = true;
      });
    } else if (user?.homeLat != null && user?.homeLng != null) {
      // No fix: fall back to the signup pin.
      setState(() {
        _lat = user!.homeLat;
        _lng = user.homeLng;
        _nearMe = true;
      });
    } else {
      setState(() {
        _nearMe = false;
        if (!silent) _locateNote = true;
      });
      return;
    }
    if (!silent) SecureStore.instance.set(StoreKeys.nearMe, '1');
  }

  void _toggleNearMe() {
    if (_nearMe || _locating) {
      _locateId++;
      setState(() {
        _locating = false;
        _nearMe = false;
        _locateNote = false;
      });
      SecureStore.instance.set(StoreKeys.nearMe, '0');
    } else {
      _enableNearMe(silent: false);
    }
  }

  Map<String, Object?> get _params => {
    'segment': _segment?.name,
    'category_id': _categoryId,
    'q': _q.trim().isEmpty ? null : _q.trim(),
    'lat': _nearMe ? _lat : null,
    'lng': _nearMe ? _lng : null,
    'radius_km': _nearMe && _lat != null ? _nearMeKm : null,
    'per_page': 50,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return QueryBuilder<List<Category>>(
      queryKey: Qk.categories(),
      fetch: () => CatalogApi.categories(),
      builder: (context, cq) {
        final all = cq.data ?? const <Category>[];
        final saleIds = machinerySaleIds(all);
        final shelf = _segment == null ? all : all.where((c) => categoryInSegment(c, _segment!, saleIds)).toList();
        final path = categoryPath(shelf, _categoryId);
        final params = _params;

        return InfiniteQueryBuilder<Listing>(
          queryKey: [...Qk.listings(params), 'feed'],
          fetchPage: (page) => DiscoveryApi.search({...params, 'page': page}),
          builder: (context, q) {
            final header = _header(context, shelf, path);
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: q.refetch,
              child: NotificationListener<ScrollNotification>(
                onNotification: (n) {
                  if (n.metrics.pixels > n.metrics.maxScrollExtent - 600) q.loadMore();
                  return false;
                },
                child: CustomScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
                      sliver: SliverToBoxAdapter(child: header),
                    ),
                    if (q.loading)
                      const SliverToBoxAdapter(child: SizedBox(height: 300, child: LoadingView()))
                    else if (q.error != null)
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: 360,
                          child: ErrorView(message: q.errorMessage, onRetry: q.refetch),
                        ),
                      )
                    else if (q.items.isEmpty)
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: 360,
                          child: EmptyState(icon: Ionicons.searchOutline, title: t.discover.nothingFound, message: t.discover.tryDifferentSearch),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        sliver: SliverGrid(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: AppSpacing.md,
                            crossAxisSpacing: AppSpacing.md,
                            mainAxisExtent: listingCardExtent((MediaQuery.sizeOf(context).width - AppSpacing.lg * 2 - AppSpacing.md) / 2),
                          ),
                          delegate: SliverChildBuilderDelegate((context, i) {
                            final l = q.items[i];
                            return ListingGridCard(listing: l, onPressed: () => context.push('/listing/${l.id}'));
                          }, childCount: q.items.length),
                        ),
                      ),
                    SliverToBoxAdapter(child: InfiniteFooter(loading: q.loadingMore)),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _header(BuildContext context, List<Category> shelf, List<Category> path) {
    final t = context.t;
    final shelves = <(Segment?, String)>[
      (null, t.common.all),
      (Segment.machinery, t.discover.equipment),
      (Segment.services, t.discover.services),
      (Segment.supplies, t.discover.supplies),
    ];
    final picked = _categoryId != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.headerTop != null) ...[widget.headerTop!, const SizedBox(height: AppSpacing.md)],
        TourTarget(
          id: 'discover.search',
          child: TextField(
            controller: _search,
            onChanged: (v) => setState(() => _q = v),
            style: const TextStyle(fontSize: AppFont.base),
            decoration: fieldDecoration(hint: t.discover.searchPlaceholder),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        // One rail that scrolls, instead of chips wrapping onto a second line.
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final s in shelves) ...[
                _Chip(
                  label: s.$2,
                  active: _segment == s.$1,
                  onPressed: () => setState(() {
                    _segment = s.$1;
                    _categoryId = null;
                  }),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              _Chip(label: '📍 ${t.requests.nearMe}', active: _nearMe, loading: _locating, onPressed: _toggleNearMe),
              const SizedBox(width: AppSpacing.lg),
            ],
          ),
        ),
        if (_locateNote) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            t.discover.locationUnavailable,
            style: const TextStyle(fontSize: AppFont.xs, color: AppColors.muted),
          ),
        ],
        if (_segment != null) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Pressable(
                  onPressed: () => _openCategories(shelf),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      border: Border.all(color: picked ? AppColors.primary : AppColors.border),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Row(
                      children: [
                        Icon(Ionicons.funnelOutline, size: 15, color: picked ? AppColors.primary : AppColors.muted),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            path.isNotEmpty ? path.map((c) => categoryName(c.name, c.slug)).join(' › ') : t.discover.allCategories,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w600, color: picked ? AppColors.primary : AppColors.muted),
                          ),
                        ),
                        const Icon(Ionicons.chevronDown, size: 16, color: AppColors.muted),
                      ],
                    ),
                  ),
                ),
              ),
              if (picked) ...[
                const SizedBox(width: AppSpacing.sm),
                Pressable(
                  onPressed: () => setState(() => _categoryId = null),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(Ionicons.close, size: 18, color: AppColors.muted),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _openCategories(List<Category> shelf) async {
    final t = context.t;
    final picked = await showModalBottomSheet<({int? id})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final mq = MediaQuery.of(ctx);
        return Padding(
          padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
          child: Container(
            constraints: BoxConstraints(maxHeight: mq.size.height * 0.82),
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
            ),
            padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, mq.padding.bottom + AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        t.newListing.category,
                        style: const TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w800),
                      ),
                    ),
                    Pressable(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Icon(Ionicons.close, size: 22, color: AppColors.muted),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Pressable(
                          onPressed: () => Navigator.pop(ctx, (id: null)),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: AppSpacing.md),
                            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                            decoration: BoxDecoration(
                              color: _categoryId == null ? AppColors.primarySoft : AppColors.card,
                              border: Border.all(color: _categoryId == null ? AppColors.primary : AppColors.border, width: 1.5),
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    t.discover.allCategories,
                                    style: TextStyle(
                                      fontSize: AppFont.base,
                                      fontWeight: FontWeight.w700,
                                      color: _categoryId == null ? AppColors.primary : AppColors.foreground,
                                    ),
                                  ),
                                ),
                                if (_categoryId == null) const Icon(Ionicons.checkmarkCircle, size: 20, color: AppColors.primary),
                              ],
                            ),
                          ),
                        ),
                        CategoryPicker(categories: shelf, selectedId: _categoryId, onPick: (c, _) => Navigator.pop(ctx, (id: c.id))),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (picked != null && mounted) setState(() => _categoryId = picked.id);
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.active, this.loading = false, required this.onPressed});
  final String label;
  final bool active, loading;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: active ? AppColors.primary : AppColors.card,
        border: Border.all(color: active ? AppColors.primary : AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (loading) ...[
            SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: active ? Colors.white : AppColors.primary)),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(color: active ? Colors.white : AppColors.foreground, fontWeight: FontWeight.w600, fontSize: AppFont.sm),
          ),
        ],
      ),
    ),
  );
}
