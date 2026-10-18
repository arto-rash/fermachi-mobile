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

        final k = context.c;
        final top = MediaQuery.paddingOf(context).top;
        final seller = l.provider;
        return Scaffold(
          body: Stack(children: [
            ListView(padding: const EdgeInsets.only(bottom: 120), children: [
              // The photos, full bleed, with the back and share buttons on them.
              Stack(children: [
                ListingGallery(listing: l, height: 380, cover: true),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 140,
                  child: const IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x8C14180E), Color(0x0014180E)]),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: top + 10,
                  left: 18,
                  right: 18,
                  child: Row(children: [
                    AppIconButton(Ionicons.chevronBack, label: t.common.back, tone: IconTone.glass,
                        onPressed: () => context.canPop() ? context.pop() : context.go(Routes.bazar)),
                    const Spacer(),
                    ShareButton(title: l.title, webPath: '/marketplace/${l.id}', glass: true),
                  ]),
                ),
              ]),
              Transform.translate(
                offset: const Offset(0, -28),
                child: DecoratedBox(
                  decoration: BoxDecoration(color: k.background, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg + 6, 22, AppSpacing.lg + 6, 0),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                        Tag(typeLabel(t, l.type), tone: TagTone.ok),
                        if (l.location.cityName?.isNotEmpty ?? false)
                          Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Ionicons.locationOutline, size: 14, color: k.muted),
                            const SizedBox(width: 4),
                            Text(l.location.cityName!, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: k.muted)),
                          ]),
                        if (l.status != 'available') StatusBadge(status: l.status),
                      ]),
                      const SizedBox(height: 8),
                      Text(l.title, style: displayStyle(size: 30, color: k.foreground)),
                      if (catLabel.isNotEmpty || catName.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(catLabel.isNotEmpty ? catLabel : catName, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: k.muted)),
                      ],
                      // A rating only once someone left one: "0.0" reads as bad.
                      if (l.ratingCount > 0) ...[const SizedBox(height: 6), Stars(value: l.ratingAvg, count: l.ratingCount)],
                      if (l.videoUrl != null && l.videoUrl!.isNotEmpty) ...[const SizedBox(height: AppSpacing.md), ListingVideo(url: l.videoUrl!)],
                      if (facts.isNotEmpty) ...[const SizedBox(height: AppSpacing.lg), _FactTiles(facts)],
                      // Who sells: a member, or the partner shop of an imported listing.
                      if (seller != null || (l.externalStoreName ?? '').isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        AppCard(
                          padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
                          child: Row(children: [
                            Avatar(name: seller?.name ?? l.externalStoreName, uri: seller?.avatarUrl, size: 48),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(seller?.name ?? l.externalStoreName!,
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: k.foreground)),
                                if (seller != null)
                                  Text(
                                    [
                                      if (seller.ratingCount != null && seller.ratingCount! > 0) '★ ${seller.ratingAvg.toStringAsFixed(1)}',
                                      if ((seller.region ?? '').isNotEmpty) titleCase(seller.region),
                                    ].join(' · '),
                                    style: TextStyle(fontSize: 12, color: k.muted),
                                  )
                                else
                                  Text(t.listing.provider, style: TextStyle(fontSize: 12, color: k.muted)),
                              ]),
                            ),
                          ]),
                        ),
                      ],
                      if ((l.description ?? '').isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.lg),
                        BodyText(l.description!, style: TextStyle(fontSize: 14, height: 1.5, color: k.subtle)),
                      ],
                      _Similar(listing: l),
                    ]),
                  ),
                ),
              ),
            ]),
            if (bookable || external)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: EdgeInsets.fromLTRB(AppSpacing.lg + 6, 14, AppSpacing.lg + 6, bottom + 14),
                  decoration: BoxDecoration(color: k.card, border: Border(top: BorderSide(color: k.border))),
                  child: external
                      ? ContactReveal(listingId: l.id)
                      : isAdmin
                          ? Text(t.listing.adminBrowseOnly, textAlign: TextAlign.center, style: TextStyle(fontSize: AppFont.sm, color: k.muted))
                          : Row(children: [
                              Expanded(
                                child: Text(priceLabel(l, t), maxLines: 1, overflow: TextOverflow.ellipsis,
                                    style: displayStyle(size: 24, color: k.foreground)),
                              ),
                              const SizedBox(width: 12),
                              AppButton(
                                l.type == 'goods' ? t.listing.orderThis : t.listing.requestThis,
                                icon: l.type == 'goods' ? Ionicons.cart : Ionicons.calendar,
                                large: true,
                                onPressed: () => context.push(Routes.book(listingId: l.id)),
                              ),
                            ]),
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
      final cols = box.maxWidth >= 520 ? 4 : 3;
      final w = (box.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final (label, value) in facts)
            Container(
              width: w,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: context.c.card,
                border: Border.all(color: context.c.border),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: context.c.muted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: context.c.foreground),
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
