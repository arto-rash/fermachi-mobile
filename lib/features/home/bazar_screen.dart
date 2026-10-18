import 'package:flutter/material.dart';

import '../../app/shell.dart';
import '../../core/i18n/locale.dart';
import 'banners.dart';
import 'market_browser.dart';

/// The Bazar tab: everything for sale, with search, the shelves, near me and
/// the category filter. Links like `/bazar?type=rental` or `?q=toxum` land
/// with that shelf or search already set.
class BazarScreen extends StatelessWidget {
  const BazarScreen({super.key, this.type, this.q});

  /// Preset shelf from a link (`?type=rental`).
  final String? type;

  /// Preset search (from the search field on Əsas).
  final String? q;

  @override
  Widget build(BuildContext context) => TabScaffold(
        title: context.t.tabs.discover,
        whatsapp: true,
        body: MarketBrowser(initialSegment: segmentFromParam(type), initialQuery: q, headerTop: const BannerStrip()),
      );
}
