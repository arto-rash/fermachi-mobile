// The E · Tarla pieces of Əsas that need data: the weather chip in the hero,
// the farmer's open tractor order and the works in season.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../app/routes.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/photos.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/photo_header.dart';
import '../../widgets/ui.dart';
import '../tractor/tractor_order_screen.dart' show trimNum;
import '../weather/farm_weather.dart' show weatherAtProvider;

/// "Şəki · 18°" on the photo; opens the forecast. Nothing until there is a
/// town to show (it shares the weather card's cached request).
class WeatherChip extends ConsumerWidget {
  const WeatherChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final at = ref.watch(weatherAtProvider);
    return QueryBuilder<Weather?>(
      queryKey: Qk.weather(at.params),
      fetch: () => WeatherApi.get(lat: at.lat, lng: at.lng),
      staleTime: const Duration(minutes: 30),
      builder: (context, q) {
        final w = q.data;
        final town = w?.town;
        if (w == null || town == null || town.isEmpty) return const SizedBox.shrink();
        final label = '$town · ${w.temperatureC.round()}°';
        return Pressable(
          onPressed: () => context.push(Routes.weather),
          semanticLabel: label,
          child: Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.38)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Ionicons.locationOutline, size: 15, color: context.c.onPhoto),
              const SizedBox(width: 5),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 120),
                child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: context.c.onPhoto)),
              ),
            ]),
          ),
        );
      },
    );
  }
}

/// The photo for a tractor job's work: the admin's upload, else ours.
({String? url, String asset}) workPhoto(TractorCatalog? catalog, int? categoryId) {
  final s = catalog?.services.where((x) => x.categoryId == categoryId).firstOrNull;
  return (url: s?.imageUrl, asset: servicePhotoAsset(s?.parentSlug));
}

/// A rounded photo (network with a bundled fallback).
class RoundedPhoto extends StatelessWidget {
  const RoundedPhoto({super.key, required this.size, required this.asset, this.url, this.radius = 14, this.height});
  final double size;
  final double? height;
  final String asset;
  final String? url;
  final double radius;
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(width: size, height: height ?? size, child: PhotoFill(url: url, asset: asset, topFade: 0, bottomFade: 0)),
      );
}

/// The farmer's latest tractor order that's still going: one tap back to it.
class YourOrderCard extends StatelessWidget {
  const YourOrderCard({super.key, required this.catalog});
  final TractorCatalog? catalog;

  static const _filters = {'kind': 'tractor_job', 'role': 'customer', 'per_page': 5};

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final k = context.c;
    return QueryBuilder<ApiPage<Booking>>(
      queryKey: [...Qk.bookings(_filters), 'home'],
      fetch: () => BookingApi.list(_filters),
      builder: (context, q) {
        final b = (q.data?.data ?? const <Booking>[]).where((b) => !const ['completed', 'cancelled'].contains(b.stage ?? b.status)).firstOrNull;
        if (b == null) return const SizedBox.shrink();
        final photo = workPhoto(catalog, b.category?.id);
        final offers = b.offersCount ?? 0;
        final line = b.stage == 'open' && offers > 0 ? t.home.offersIn(n: offers) : (t.tractorJob.stage[b.stage ?? ''] ?? '');
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: AppCard(
            padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
            onPressed: () => context.push(Routes.booking(b.id)),
            child: Row(children: [
              RoundedPhoto(size: 56, url: photo.url, asset: photo.asset),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.home.yourOrder.toUpperCase(), style: eyebrowStyle(color: k.green, size: 11)),
                  const SizedBox(height: 2),
                  Text('${categoryName(b.category?.name, b.category?.slug)}, ${trimNum(b.estimatedHectares ?? 0)} ${t.common.ha}',
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: k.foreground)),
                  if (line.isNotEmpty) Text(line, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: k.muted)),
                ]),
              ),
              if (b.stage == 'open' && offers > 0) ...[Tag('$offers', tone: TagTone.accent), const SizedBox(width: 6)],
              Icon(Ionicons.chevronForward, size: 18, color: k.muted),
            ]),
          ),
        );
      },
    );
  }
}

/// "Mövsümün işləri": the works in season this month (else the most ordered
/// lately), each a photo card with the usual price; a tap starts the order.
class SeasonRow extends StatelessWidget {
  const SeasonRow({super.key, required this.catalog, required this.onOrder});
  final TractorCatalog catalog;

  /// Opens the order wizard (null: the whole catalogue).
  final void Function(TractorService? work) onOrder;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final k = context.c;
    var works = catalog.services.where((s) => s.inSeason == true).toList();
    if (works.isEmpty) {
      works = [...catalog.services]..sort((a, b) {
          final byOrders = (b.ordersLast90d ?? 0).compareTo(a.ordersLast90d ?? 0);
          return byOrders != 0 ? byOrders : a.sortOrder.compareTo(b.sortOrder);
        });
      works = works.take(4).toList();
    }
    if (works.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Text(t.home.seasonTitle, style: context.tt.titleLarge)),
        TextLink(t.home.allN(n: catalog.services.length), onPressed: () => onOrder(null)),
      ]),
      const SizedBox(height: AppSpacing.sm),
      SizedBox(
        height: 160,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          itemCount: works.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, i) {
            final s = works[i];
            final name = categoryName(s.name, s.slug);
            return Pressable(
              onPressed: () => onOrder(s),
              semanticLabel: name,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  width: 150,
                  height: 160,
                  child: Stack(fit: StackFit.expand, children: [
                    PhotoFill(url: s.imageUrl, asset: servicePhotoAsset(s.parentSlug), topFade: 0, bottomFade: 0.65),
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(name, maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: k.onPhoto)),
                        Text(t.home.avgPerHa(price: trimNum(s.referencePricePerHa)),
                            style: TextStyle(fontSize: 12, color: k.onPhoto.withValues(alpha: 0.9))),
                      ]),
                    ),
                  ]),
                ),
              ),
            );
          },
        ),
      ),
    ]);
  }
}
