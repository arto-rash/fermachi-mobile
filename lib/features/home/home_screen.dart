import 'package:flutter/material.dart';
import 'package:fermachi/core/tour.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/shell.dart';
import '../../core/auth.dart';
import '../../core/i18n/locale.dart';
import '../../core/theme/tokens.dart';
import '../weather/weather_banner.dart';
import 'banners.dart';
import 'market_browser.dart';

/// Home is the marketplace: banners and FermachiAI on top, then everything
/// for sale. Admins land on their console instead.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, this.type, this.browse = false});

  /// Preset shelf from a link (`?type=rental`).
  final String? type;

  /// Admins normally land on their console; `?browse=1` lets them shop.
  final bool browse;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(authProvider).hasRole('admin') && !browse) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/admin');
      });
    }
    return TabScaffold(
      title: context.t.tabs.home,
      whatsapp: true,
      body: MarketBrowser(
        initialSegment: segmentFromParam(type),
        headerTop: Column(children: [
          const BannerCarousel(),
          TourTarget(id: 'home.ai', child: AiBanner(onPressed: () => context.push('/ai?new=1'))),
          const SizedBox(height: AppSpacing.md),
          TourTarget(id: 'home.weather', child: WeatherBanner(onPressed: () => context.push('/weather'))),
          const SizedBox(height: AppSpacing.md),
          TourTarget(id: 'home.auctions', child: AuctionBanner(onPressed: () => context.push('/auctions'))),
          const SizedBox(height: AppSpacing.md),
          TourTarget(id: 'home.news', child: NewsBanner(onPressed: () => context.push('/news'))),
        ]),
      ),
    );
  }
}

/// Hidden tab kept for deep links (?type=…); same browser, preset shelf.
