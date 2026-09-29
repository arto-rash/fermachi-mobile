import 'package:flutter/material.dart';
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
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(authProvider).hasRole('admin')) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/admin');
      });
    }
    return TabScaffold(
      title: context.t.tabs.home,
      whatsapp: true,
      body: MarketBrowser(
        headerTop: Column(children: [
          const BannerCarousel(),
          AiBanner(onPressed: () => context.push('/ai?new=1')),
          const SizedBox(height: AppSpacing.md),
          WeatherBanner(onPressed: () => context.push('/weather')),
          const SizedBox(height: AppSpacing.md),
          AuctionBanner(onPressed: () => context.push('/auctions')),
        ]),
      ),
    );
  }
}

/// Hidden tab kept for deep links (?type=…); same browser, preset shelf.
class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key, this.type});
  final String? type;
  @override
  Widget build(BuildContext context) =>
      TabScaffold(title: context.t.tabs.discover, body: MarketBrowser(initialSegment: segmentFromParam(type)));
}
