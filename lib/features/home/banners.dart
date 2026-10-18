// Home banners: FermachiAI (with the bobbing mascot), live auctions, and the
// admin promo carousel. Port of AiBanner / AuctionBanner / BannerCarousel.

import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../news/news_screens.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/cards.dart';
import '../../widgets/ui.dart' show Pressable, cacheW;

/// The gold FermachiAI panel.
class AiBanner extends StatelessWidget {
  const AiBanner({super.key, required this.onPressed});
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Bouncy(
      onPressed: onPressed,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(color: context.c.accent, borderRadius: BorderRadius.circular(AppRadius.xl), boxShadow: AppShadow.card),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.ai.title, style: displayStyle(size: AppFont.lg, weight: FontWeight.w700, color: context.c.onAccent)),
              const SizedBox(height: 2),
              Text(t.ai.subtitle, style: TextStyle(fontSize: AppFont.sm, color: context.c.onAccent.withValues(alpha: 0.75))),
            ]),
          ),
          const SizedBox(width: AppSpacing.md),
          const MiniBot(),
          const SizedBox(width: AppSpacing.md),
          Icon(Ionicons.chevronForward, size: 20, color: context.c.onAccent.withValues(alpha: 0.75)),
        ]),
      ),
    );
  }
}

/// Tiny geometric robot with a gentle bob and a blink — the guide mascot.
class MiniBot extends StatefulWidget {
  const MiniBot({super.key});
  @override
  State<MiniBot> createState() => _MiniBotState();
}

class _MiniBotState extends State<MiniBot> with TickerProviderStateMixin {
  late final _bob = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000))..repeat();
  late final _blink = AnimationController(vsync: this, duration: const Duration(milliseconds: 2630))..repeat();

  @override
  void dispose() {
    _bob.dispose();
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const shell = Color(0xFFFFFDF6), dark = Color(0xFF33240A);
    return AnimatedBuilder(
      animation: Listenable.merge([_bob, _blink]),
      builder: (context, _) {
        // 0 → -4 → 0 over two seconds.
        final y = -4 * math.sin(_bob.value * math.pi);
        // Hold open 2400 ms, close in 90, reopen in 140.
        final ms = _blink.value * 2630;
        final eye = ms < 2400 ? 1.0 : ms < 2490 ? 1 - (ms - 2400) / 90 * 0.88 : 0.12 + (ms - 2490) / 140 * 0.88;
        Widget eyeBox() => Transform.scale(
              scaleY: eye,
              child: Container(width: 8, height: 13, decoration: BoxDecoration(color: dark, borderRadius: BorderRadius.circular(4))),
            );
        return Transform.translate(
          offset: Offset(0, y),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 7, height: 7, decoration: const BoxDecoration(color: dark, shape: BoxShape.circle)),
            const SizedBox(height: 1),
            Container(width: 3, height: 7, decoration: BoxDecoration(color: dark, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 1),
            Container(
              width: 46,
              height: 34,
              decoration: BoxDecoration(color: shell, borderRadius: BorderRadius.circular(11)),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [eyeBox(), const SizedBox(width: 9), eyeBox()]),
            ),
            const SizedBox(height: 2),
            Container(
              width: 34,
              height: 16,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: shell,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(4),
                  bottomLeft: Radius.circular(9),
                  bottomRight: Radius.circular(9),
                ),
              ),
              child: Container(width: 14, height: 4, decoration: BoxDecoration(color: context.c.accent, borderRadius: BorderRadius.circular(2))),
            ),
          ]),
        );
      },
    );
  }
}

/// How many lots are live now, and a tap to see them.
class AuctionBanner extends StatelessWidget {
  const AuctionBanner({super.key, required this.onPressed});
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    const params = {'status': 'live', 'per_page': 1};
    return QueryBuilder<ApiPage<Auction>>(
      queryKey: Qk.auctions(params),
      fetch: () => AuctionApi.list(params),
      staleTime: const Duration(minutes: 1),
      builder: (context, q) {
        final total = q.data?.total ?? 0;
        return Bouncy(
          onPressed: onPressed,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: context.c.card,
              border: Border.all(color: context.c.border),
              borderRadius: BorderRadius.circular(AppRadius.xl),
              boxShadow: AppShadow.card,
            ),
            child: Row(children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: context.c.primarySoft, borderRadius: BorderRadius.circular(AppRadius.lg)),
                child: Icon(Icons.gavel_outlined, size: 22, color: context.c.primary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.auction.title, style: TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w800, color: context.c.foreground)),
                  const SizedBox(height: 2),
                  Text(total > 0 ? t.auction.liveCount(n: total) : t.auction.subtitle,
                      style: TextStyle(fontSize: AppFont.sm, color: context.c.muted)),
                ]),
              ),
              Icon(Ionicons.chevronForward, size: 20, color: context.c.mutedSoft),
            ]),
          ),
        );
      },
    );
  }
}

/// The latest agrarian headline, and a tap to the news.
class NewsBanner extends StatelessWidget {
  const NewsBanner({super.key, required this.onPressed});
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return newsQuery(builder: (context, q) {
      final latest = q.data?.firstOrNull;
      // Nothing to show when the feed is down: the card just steps aside.
      if (q.error != null || (!q.loading && latest == null)) return const SizedBox.shrink();
      return Bouncy(
        onPressed: onPressed,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: context.c.card,
            border: Border.all(color: context.c.border),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadow.card,
          ),
          child: Row(children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: context.c.primarySoft, shape: BoxShape.circle),
              child: Icon(Ionicons.newspaperOutline, size: 22, color: context.c.primary),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.news.title, style: TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w800, color: context.c.foreground)),
                const SizedBox(height: 2),
                Text(latest?.title ?? t.news.subtitle,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: AppFont.sm, color: context.c.muted)),
              ]),
            ),
            Icon(Ionicons.chevronForward, size: 20, color: context.c.mutedSoft),
          ]),
        ),
      );
    });
  }
}

// Every banner shows at one locked shape, so designed artwork is never cropped
// and the carousel never resizes between slides. Mirrors web/lib/banner.ts.
const double _aspect = 16 / 9, _maxHeight = 260;

/// Admin promo banners: swipeable, auto-advance every 5 s, tap opens the link.
/// Bazar's slim promo strip (E · Tarla): the first banner as a 104pt photo
/// band, darkened from the left under its title. Nothing without banners.
class BannerStrip extends StatelessWidget {
  const BannerStrip({super.key});

  @override
  Widget build(BuildContext context) => QueryBuilder<List<PromoBanner>>(
        queryKey: Qk.banners,
        fetch: BannersApi.list,
        staleTime: const Duration(minutes: 5),
        builder: (context, q) {
          final b = q.data?.firstOrNull;
          if (b == null) return const SizedBox.shrink();
          final caption = (b.title ?? '').isNotEmpty && b.showTitle;
          return Pressable(
            onPressed: () => openBannerLink(context, b),
            semanticLabel: b.title ?? '',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 104,
                child: Stack(fit: StackFit.expand, children: [
                  ColoredBox(color: context.c.borderSoft),
                  CachedNetworkImage(imageUrl: b.imageUrl, fit: BoxFit.cover, memCacheWidth: cacheW(context, MediaQuery.sizeOf(context).width)),
                  if (caption) ...[
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [Color(0xD114180E), Color(0x1A14180E)]),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      right: 90,
                      top: 0,
                      bottom: 0,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(b.title!, maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: displayStyle(size: 20, color: context.c.onPhoto)),
                      ),
                    ),
                  ],
                ]),
              ),
            ),
          );
        },
      );
}

/// Opens a banner's link: a web address outside the app, a path inside it.
void openBannerLink(BuildContext context, PromoBanner b) {
  final link = b.linkUrl?.trim() ?? '';
  if (link.isEmpty) return;
  if (RegExp(r'^https?://', caseSensitive: false).hasMatch(link)) {
    launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication);
  } else {
    context.push(link);
  }
}

class BannerCarousel extends StatefulWidget {
  const BannerCarousel({super.key});
  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  final _pc = PageController();
  int _index = 0;
  Timer? _timer;
  int _count = 0;

  @override
  void dispose() {
    _timer?.cancel();
    _pc.dispose();
    super.dispose();
  }

  void _arm(int count) {
    if (count == _count) return;
    _count = count;
    _timer?.cancel();
    if (count <= 1) return;
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_pc.hasClients) return;
      final next = (_index + 1) % _count;
      _pc.animateToPage(next, duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
    });
  }

  void _open(PromoBanner b) => openBannerLink(context, b);

  @override
  Widget build(BuildContext context) => QueryBuilder<List<PromoBanner>>(
        queryKey: Qk.banners,
        fetch: BannersApi.list,
        staleTime: const Duration(minutes: 5),
        builder: (context, q) {
          final banners = q.data ?? const <PromoBanner>[];
          WidgetsBinding.instance.addPostFrameCallback((_) => _arm(banners.length));
          if (banners.isEmpty) return const SizedBox.shrink();
          const aspect = _aspect;
          return LayoutBuilder(builder: (context, c) {
            final slideW = math.min(c.maxWidth, (_maxHeight * aspect).roundToDouble());
            final height = (slideW / aspect).roundToDouble();
            final fullW = c.maxWidth + AppSpacing.lg * 2;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Column(children: [
                // The pager bleeds past the page gutter to the screen edges, and
                // each slide keeps its gutter as padding: at rest nothing moves,
                // mid-swipe the cards have a gap and slide off the screen edge
                // instead of being sliced at the gutter.
                SizedBox(
                  width: c.maxWidth,
                  height: height,
                  child: OverflowBox(
                    maxWidth: fullW,
                    minWidth: fullW,
                    child: PageView.builder(
                      controller: _pc,
                      itemCount: banners.length,
                      onPageChanged: (i) => setState(() => _index = i),
                      itemBuilder: (_, i) => Padding(
                        padding: EdgeInsets.symmetric(horizontal: (fullW - slideW) / 2),
                        child: _Slide(banner: banners[i], w: slideW, h: height, onTap: () => _open(banners[i])),
                      ),
                    ),
                  ),
                ),
                if (banners.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      for (var i = 0; i < banners.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: i == _index ? 18 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: i == _index ? context.c.primary : context.c.border,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                    ]),
                  ),
              ]),
            );
          });
        },
      );
}

class _Slide extends StatelessWidget {
  const _Slide({required this.banner, required this.w, required this.h, required this.onTap});
  final PromoBanner banner;
  final double w, h;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = banner.crop;
    // Show only the stored rectangle: scale the picture to 1/crop of the slot
    // and slide it so the rectangle's corner lands on the slot's corner.
    final Widget image = c == null || c.w <= 0 || c.h <= 0
        ? CachedNetworkImage(imageUrl: banner.imageUrl, width: w, height: h, fit: BoxFit.cover)
        : Stack(children: [
            Positioned(
              left: -(c.x / c.w) * w,
              top: -(c.y / c.h) * h,
              width: w / c.w,
              height: h / c.h,
              child: CachedNetworkImage(imageUrl: banner.imageUrl, fit: BoxFit.cover),
            ),
          ]);
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Container(
          color: context.c.borderSoft,
          child: Stack(children: [
            Positioned.fill(child: image),
            // Artwork with its own headline turns the caption off.
            if ((banner.title ?? '').isNotEmpty && banner.showTitle)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xl, AppSpacing.lg, AppSpacing.md),
                  color: const Color(0xFF14180E).withValues(alpha: 0.55),
                  child: Text(banner.title!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: AppFont.lg)),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
