import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import '../core/tour.dart';
import 'ui.dart';

/// Everything you can do in the app, opened by the big "+" in the tab bar.
/// One tap per row, one destination per tap.
Future<void> showServicesSheet(BuildContext context) {
  if (_openSheet?.isActive ?? false) return Future.value();
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.t.common.cancel,
    barrierColor: const Color(0xFF0C1710).withValues(alpha: 0.45),
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (ctx, _, _) {
      _openSheet = ModalRoute.of(ctx);
      return const _ServicesSheet();
    },
    transitionBuilder: (ctx, anim, _, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInQuad);
      return Align(
        alignment: Alignment.bottomCenter,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(curved),
          child: child,
        ),
      );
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
  _Row((c) => c.t.home.placeAnOrder, Ionicons.cart, '/book'),
  _Row((c) => c.t.home.postRequest, Ionicons.megaphone, '/book?mode=request'),
  _Row((c) => c.t.home.postListing, Ionicons.pricetag, '/listings/new'),
  _Row((c) => c.t.auction.title, Icons.gavel, '/auctions'),
  _Row((c) => c.t.weather.title, Ionicons.partlySunny, '/weather'),
  _Row((c) => c.t.news.title, Ionicons.newspaper, '/news'),
  _Row((c) => c.t.auction.mine, Ionicons.ribbon, '/auctions/mine'),
  _Row((c) => c.t.ai.title, Ionicons.sparkles, '/ai?new=1'),
  _Row((c) => c.t.tabs.farms, Ionicons.map, '/farms'),
  _Row((c) => c.t.equipment.myEquipment, Ionicons.construct, '/equipment'),
  _Row((c) => c.t.support.title, Ionicons.chatbubbles, '/support'),
];

class _ServicesSheet extends StatelessWidget {
  const _ServicesSheet();

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Material(
      color: Colors.transparent,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: AppShadow.raised,
        ),
        padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, bottom + AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
              ),
            ),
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
