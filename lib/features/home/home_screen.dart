import 'package:flutter/material.dart';
import 'package:fermachi/core/tour.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/shell.dart';
import '../../core/i18n/locale.dart';
import '../../app/layout.dart';
import '../../core/theme/tokens.dart';
import '../weather/weather_banner.dart';
import 'banners.dart';
import 'market_browser.dart';
import '../../app/routes.dart';

/// Home is the marketplace: banners and FermachiAI on top, then everything
/// for sale. (Admins land on their console: see the router's redirect.)
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, this.type});

  /// Preset shelf from a link (`?type=rental`).
  final String? type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TabScaffold(
      title: context.t.tabs.home,
      whatsapp: true,
      body: MarketBrowser(
        initialSegment: segmentFromParam(type),
        headerTop: Builder(
          builder: (context) {
            final ai = TourTarget(
              id: 'home.ai',
              child: AiBanner(onPressed: () => context.push(Routes.newAiChat)),
            );
            final weather = TourTarget(
              id: 'home.weather',
              child: WeatherBanner(onPressed: () => context.push(Routes.weather)),
            );
            // HƏRRAC (disabled): the auction card.
            // final auctions = TourTarget(
            //   id: 'home.auctions',
            //   child: AuctionBanner(onPressed: () => context.push(Routes.auctions)),
            // );
            final news = TourTarget(
              id: 'home.news',
              child: NewsBanner(onPressed: () => context.push(Routes.news)),
            );
            const gap = SizedBox(height: AppSpacing.md);
            // Tablets: the four cards two by two.
            if (context.isWide) {
              Widget pair(Widget a, Widget b) => IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: a),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: b),
                  ],
                ),
              );
              // HƏRRAC (disabled): restore pair(auctions, news) in place of news.
              return Column(children: [const BannerCarousel(), pair(ai, weather), gap, news]);
            }
            // HƏRRAC (disabled): restore `auctions, gap,` before news.
            return Column(children: [const BannerCarousel(), ai, gap, weather, gap, news]);
          },
        ),
      ),
    );
  }
}

/// Hidden tab kept for deep links (?type=…); same browser, preset shelf.
