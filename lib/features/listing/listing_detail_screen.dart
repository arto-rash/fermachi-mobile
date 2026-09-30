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
        // A lot is bid on, not ordered: its home is the auction screen.
        if (l.saleMode == 'auction' && l.auction != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) context.pushReplacement(Routes.auction(l.auction!.id));
          });
          return const Scaffold(body: LoadingView());
        }

        final attrs = l.attributes.entries.where((e) => e.value != null && '${e.value}'.isNotEmpty).toList();
        final external = l.isExternal == true;
        final bookable = l.status == 'available' && !external;
        final catLabel = categoryPathLabel(l.categoryPath?.map((n) => (name: n.name, slug: n.slug)));
        final catName = categoryName(l.category?.name, l.category?.slug);
        final hasDetails = l.quantityAvailable != null ||
            (l.location.cityName?.isNotEmpty ?? false) ||
            l.location.serviceRadiusKm != null ||
            l.distanceKm != null;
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
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5, color: AppColors.primary),
                  ),
                  const SizedBox(height: 6),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: Text(l.title, style: const TextStyle(fontSize: AppFont.xl, fontWeight: FontWeight.w800, color: AppColors.foreground)),
                    ),
                    if (l.status != 'available') ...[const SizedBox(width: AppSpacing.sm), StatusBadge(status: l.status)],
                  ]),
                  const SizedBox(height: 6),
                  Text(priceLabel(l, t), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.primary)),
                  // A rating only once someone left one: "0.0" reads as bad.
                  if (l.ratingCount > 0) ...[const SizedBox(height: 6), Stars(value: l.ratingAvg, count: l.ratingCount)],
                  if (hasDetails) ...[
                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        SectionHeader(t.listing.details),
                        if (l.quantityAvailable != null)
                          InfoRow(icon: Ionicons.cubeOutline, label: t.listing.available, value: '${_num(l.quantityAvailable!)}${l.unit != null ? ' ${l.unit}' : ''}'),
                        if (l.location.cityName?.isNotEmpty ?? false)
                          InfoRow(icon: Ionicons.locationOutline, label: t.listing.city, value: l.location.cityName),
                        if (l.location.serviceRadiusKm != null)
                          InfoRow(icon: Ionicons.navigateOutline, label: t.listing.serviceRadius, value: '${_num(l.location.serviceRadiusKm!)} ${t.common.km}'),
                        if (l.distanceKm != null)
                          InfoRow(icon: Ionicons.locationOutline, label: t.listing.distance, value: '${l.distanceKm!.toStringAsFixed(1)} ${t.common.km}'),
                      ]),
                    ),
                  ],
                  if (attrs.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        SectionHeader(t.listing.specs),
                        for (final e in attrs) InfoRow(icon: Ionicons.ellipseOutline, label: attributeLabel(t, e.key), value: '${e.value}'),
                      ]),
                    ),
                  ],
                  if ((l.description ?? '').isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        SectionHeader(t.listing.about),
                        BodyText(l.description!, style: const TextStyle(color: AppColors.muted)),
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
                                style: const TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w700, color: AppColors.foreground)),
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
                              Text(l.provider!.name, style: const TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w700, color: AppColors.foreground)),
                              if ((l.provider!.region ?? '').isNotEmpty) MutedText(titleCase(l.provider!.region)),
                            ]),
                          ),
                          Stars(value: l.provider!.ratingAvg, count: l.provider!.ratingCount, size: 12),
                        ]),
                      ]),
                    ),
                  ],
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
                  decoration: const BoxDecoration(color: AppColors.card, border: Border(top: BorderSide(color: AppColors.border))),
                  child: external
                      ? ContactReveal(listingId: l.id)
                      : isAdmin
                          ? Text(t.listing.adminBrowseOnly, textAlign: TextAlign.center, style: const TextStyle(fontSize: AppFont.sm, color: AppColors.muted))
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
