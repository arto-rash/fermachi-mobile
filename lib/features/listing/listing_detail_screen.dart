import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/auth.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/cards.dart';
import '../../widgets/listing_video.dart';
import '../../widgets/share_button.dart';
import '../../widgets/ui.dart';
import 'contact_reveal.dart';
import '../../app/layout.dart';
import '../../app/routes.dart';

String _num(num n) => n == n.roundToDouble() ? n.round().toString() : n.toString();

/// Public listing detail.
class ListingDetailScreen extends ConsumerWidget {
  const ListingDetailScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final isAdmin = ref.watch(authProvider).hasRole('admin');
    return QueryBuilder<Listing>(
      queryKey: Qk.listing(id),
      fetch: () => DiscoveryApi.get(id),
      builder: (context, q) {
        final l = q.data;
        if (q.loading) return Scaffold(appBar: AppBar(title: Text(t.nav.listing)), body: const LoadingView());
        if (l == null) {
          return Scaffold(
            appBar: AppBar(title: Text(t.nav.listing)),
            body: ErrorView(message: q.error != null ? q.errorMessage : t.common.notFound, onRetry: q.refetch),
          );
        }
        // HƏRRAC (disabled): the API 404s lots now, so this never runs.
        // // A lot is bid on, not ordered: its home is the auction screen.
        // if (l.saleMode == 'auction' && l.auction != null) {
        //   WidgetsBinding.instance.addPostFrameCallback((_) {
        //     if (context.mounted) context.pushReplacement(Routes.auction(l.auction!.id));
        //   });
        //   return const Scaffold(body: LoadingView());
        // }

        final attrs = l.attributes.entries.where((e) => e.value != null && '${e.value}'.isNotEmpty).toList();
        final external = l.isExternal == true;
        final bookable = l.status == 'available' && !external;
        final catLabel = categoryPathLabel(l.categoryPath?.map((n) => (name: n.name, slug: n.slug)));
        final catName = categoryName(l.category?.name, l.category?.slug);
        // Every fact as a tile (label over value), details first, then specs.
        final facts = <(String, String)>[
          if (l.quantityAvailable != null) (t.listing.available, '${_num(l.quantityAvailable!)}${l.unit != null ? ' ${l.unit}' : ''}'),
          if (l.location.cityName?.isNotEmpty ?? false) (t.listing.city, l.location.cityName!),
          if (l.location.serviceRadiusKm != null) (t.listing.serviceRadius, '${_num(l.location.serviceRadiusKm!)} ${t.common.km}'),
          if (l.distanceKm != null) (t.listing.distance, '${l.distanceKm!.toStringAsFixed(1)} ${t.common.km}'),
          for (final e in attrs) (attributeLabel(t, e.key), '${e.value}'),
        ];
        final bottom = MediaQuery.paddingOf(context).bottom;

        return Scaffold(
          appBar: AppBar(
            title: Text(l.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            actions: [ShareButton(title: l.title, webPath: '/marketplace/${l.id}')],
          ),
          body: Stack(children: [
            ListView(padding: const EdgeInsets.only(bottom: 120), children: [
              ListingGallery(listing: l, height: 240),
              if (l.videoUrl != null && l.videoUrl!.isNotEmpty) ListingVideo(url: l.videoUrl!),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(
                    azUpper(catLabel.isNotEmpty ? catLabel : (catName.isNotEmpty ? catName : typeLabel(t, l.type))),
                    maxLines: 2,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5, color: context.c.primary),
                  ),
                  const SizedBox(height: 6),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: Text(l.title, style: TextStyle(fontSize: AppFont.xl, fontWeight: FontWeight.w800, color: context.c.foreground)),
                    ),
                    if (l.status != 'available') ...[const SizedBox(width: AppSpacing.sm), StatusBadge(status: l.status)],
                  ]),
                  const SizedBox(height: 6),
                  Text(priceLabel(l, t), style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: context.c.primary)),
                  // A rating only once someone left one: "0.0" reads as bad.
                  if (l.ratingCount > 0) ...[const SizedBox(height: 6), Stars(value: l.ratingAvg, count: l.ratingCount)],
                  if (facts.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        SectionHeader(attrs.isNotEmpty ? t.listing.specs : t.listing.details),
                        _FactTiles(facts),
                      ]),
                    ),
                  ],
                  if ((l.description ?? '').isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        SectionHeader(t.listing.about),
                        BodyText(l.description!, style: TextStyle(color: context.c.muted)),
                      ]),
                    ),
                  ],
                  // No member behind an imported listing: name the partner shop.
                  if (l.provider == null && (l.externalStoreName ?? '').isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        SectionHeader(t.listing.provider),
                        Row(children: [
                          Avatar(name: l.externalStoreName, size: 44),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(l.externalStoreName!,
                                style: TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w700, color: context.c.foreground)),
                          ),
                        ]),
                      ]),
                    ),
                  ],
                  if (l.provider != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        SectionHeader(t.listing.provider),
                        Row(children: [
                          Avatar(name: l.provider!.name, uri: l.provider!.avatarUrl, size: 44),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(l.provider!.name, style: TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w700, color: context.c.foreground)),
                              if ((l.provider!.region ?? '').isNotEmpty) MutedText(titleCase(l.provider!.region)),
                            ]),
                          ),
                          Stars(value: l.provider!.ratingAvg, count: l.provider!.ratingCount, size: 12),
                        ]),
                      ]),
                    ),
                  ],
                  _Similar(listing: l),
                ]),
              ),
            ]),
            if (bookable || external)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, bottom + AppSpacing.md),
                  decoration: BoxDecoration(color: context.c.card, border: Border(top: BorderSide(color: context.c.border))),
                  child: external
                      ? ContactReveal(listingId: l.id)
                      : isAdmin
                          ? Text(t.listing.adminBrowseOnly, textAlign: TextAlign.center, style: TextStyle(fontSize: AppFont.sm, color: context.c.muted))
                          : AppButton(
                              l.type == 'goods' ? t.listing.orderThis : t.listing.requestThis,
                              icon: l.type == 'goods' ? Ionicons.cart : Ionicons.calendar,
                              full: true,
                              onPressed: () => context.push(Routes.book(listingId: l.id)),
                            ),
                ),
              ),
          ]),
        );
      },
    );
  }
}

/// Facts as tiles: a small muted label over the value, two to a row on a
/// phone (three on a tablet).
class _FactTiles extends StatelessWidget {
  const _FactTiles(this.facts);
  final List<(String, String)> facts;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gap = AppSpacing.sm;
      final cols = box.maxWidth >= 520 ? 3 : 2;
      final w = (box.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final (label, value) in facts)
            Container(
              width: w,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(color: context.c.borderSoft, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: AppFont.xs, color: context.c.muted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: context.c.foreground),
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );
}

/// Up to four other listings from the same category (the leaf, else its
/// root), as on the web, so a sparse listing doesn't end the screen. Hidden
/// when there are none or the lookup fails.
class _Similar extends StatelessWidget {
  const _Similar({required this.listing});
  final Listing listing;

  Future<List<Listing>> _fetch() async {
    final l = listing;
    final ids = {if (l.category?.id != null) l.category!.id, if (l.categoryPath?.isNotEmpty ?? false) l.categoryPath!.first.id};
    final seen = {l.id};
    final out = <Listing>[];
    for (final id in ids) {
      try {
        final page = await DiscoveryApi.search({'category_id': id, 'per_page': 9});
        for (final s in page.data) {
          if (s.saleMode != 'auction' && seen.add(s.id)) out.add(s);
        }
      } catch (_) {
        // A failed lookup only drops the row.
      }
      if (out.length >= 4) break;
    }
    return out.take(4).toList();
  }

  @override
  Widget build(BuildContext context) => QueryBuilder<List<Listing>>(
    queryKey: ['listing-similar', listing.id],
    fetch: _fetch,
    builder: (context, q) {
      final items = q.data ?? const <Listing>[];
      if (items.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(context.t.listing.similar),
            LayoutBuilder(
              builder: (context, box) => GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                gridDelegate: cardGrid(
                  box.maxWidth,
                  spacing: AppSpacing.md,
                  extentFor: (double w) => listingCardExtent(w, MediaQuery.textScalerOf(context)),
                ),
                itemCount: items.length,
                itemBuilder: (context, i) => ListingGridCard(listing: items[i], onPressed: () => context.push(Routes.listing(items[i].id))),
              ),
            ),
          ],
        ),
      );
    },
  );
}
