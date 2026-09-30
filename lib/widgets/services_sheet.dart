import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import '../core/tour.dart';
import 'ui.dart';
import '../app/routes.dart';

/// Everything you can do in the app, opened by the big "+" in the tab bar.
/// One tap per row, one destination per tap.
Future<void> showServicesSheet(BuildContext context) {
  if (_openSheet?.isActive ?? false) return Future.value();
  // A standard modal sheet: drag down or tap outside to close, safe-area
  // aware, scrollable when the rows outgrow the screen.
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: AppColors.card,
    barrierColor: const Color(0xFF0C1710).withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) {
      _openSheet = ModalRoute.of(ctx);
      return const _ServicesSheet();
    },
  );
}

ModalRoute<dynamic>? _openSheet;

/// Whether the sheet is up (the tour opens it itself on its menu steps).
bool get servicesSheetOpen => _openSheet?.isActive ?? false;

/// Close the sheet if it's open (the tour holds it open for two steps).
void closeServicesSheet() {
  final route = _openSheet;
  _openSheet = null;
  if (route == null || !route.isActive) return;
  final nav = route.navigator;
  if (nav == null) return;
  route.isCurrent ? nav.pop() : nav.removeRoute(route);
}

class _Row {
  const _Row(this.label, this.icon, this.path);
  final String Function(BuildContext) label;
  final IconData icon;
  final String path;
}

final _rows = <_Row>[
  _Row((c) => c.t.home.placeAnOrder, Ionicons.cart, Routes.book()),
  _Row((c) => c.t.home.postRequest, Ionicons.megaphone, Routes.postRequest),
  _Row((c) => c.t.home.postListing, Ionicons.pricetag, Routes.newListing()),
  _Row((c) => c.t.auction.title, Icons.gavel, Routes.auctions),
  _Row((c) => c.t.weather.title, Ionicons.partlySunny, Routes.weather),
  _Row((c) => c.t.news.title, Ionicons.newspaper, Routes.news),
  _Row((c) => c.t.auction.mine, Ionicons.ribbon, Routes.myAuctions),
  _Row((c) => c.t.ai.title, Ionicons.sparkles, Routes.newAiChat),
  _Row((c) => c.t.tabs.farms, Ionicons.map, Routes.farms),
  _Row((c) => c.t.equipment.myEquipment, Ionicons.construct, Routes.equipment),
  _Row((c) => c.t.support.title, Ionicons.chatbubbles, Routes.support),
];

class _ServicesSheet extends StatelessWidget {
  const _ServicesSheet();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(
              context.t.home.services,
              style: const TextStyle(fontSize: AppFont.xl, fontWeight: FontWeight.w800, color: AppColors.foreground),
            ),
          ),
          // Two tour targets: the "make something" rows, then the rest.
          TourTarget(
            id: 'services.create',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (var i = 0; i < 3; i++) _tile(context, i)],
            ),
          ),
          TourTarget(
            id: 'services.more',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (var i = 3; i < _rows.length; i++) _tile(context, i)],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, int i) => Pressable(
    pressedOpacity: 0.6,
    onPressed: () {
      final router = GoRouter.of(context);
      Navigator.of(context).pop();
      router.push(_rows[i].path);
    },
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        border: i == 0 ? null : const Border(top: BorderSide(color: AppColors.borderSoft)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(AppRadius.lg)),
            child: Icon(_rows[i].icon, size: 21, color: AppColors.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              _rows[i].label(context),
              style: const TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w600, color: AppColors.foreground),
            ),
          ),
          const Icon(Ionicons.chevronForward, size: 18, color: AppColors.mutedSoft),
        ],
      ),
    ),
  );
}
