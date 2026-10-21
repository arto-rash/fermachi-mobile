import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../core/auth.dart';
import '../core/i18n/locale.dart';
import '../core/query.dart';
import '../core/theme/tokens.dart';
import '../core/tour.dart';
import '../data/api.dart';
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
    backgroundColor: context.c.card,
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
  // HƏRRAC (disabled): _Row((c) => c.t.auction.title, Icons.gavel, Routes.auctions),
  _Row((c) => c.t.weather.title, Ionicons.partlySunny, Routes.weather),
  _Row((c) => c.t.news.title, Ionicons.newspaper, Routes.news),
  // HƏRRAC (disabled): _Row((c) => c.t.auction.mine, Ionicons.ribbon, Routes.myAuctions),
  _Row((c) => c.t.ai.title, Ionicons.sparkles, Routes.newAiChat),
  _Row((c) => c.t.tabs.farms, Ionicons.map, Routes.farms),
  _Row((c) => c.t.equipment.myEquipment, Ionicons.construct, Routes.equipment),
  _Row((c) => c.t.support.title, Ionicons.chatbubbles, Routes.support),
];

/// Tractor rows by account type: a farmer orders work (once it's open), an
/// owner looks for nearby jobs, an operator answers invites. They sit after the tour's three "create" rows.
List<_Row> _tractorRows(bool farmer, bool owner, bool operator, bool open) => [
      if (farmer && open) _Row((c) => c.t.tractorJob.orderTitle, Icons.agriculture, Routes.tractorOrder),
      if (owner) _Row((c) => c.t.tractorJob.nearbyTitle, Ionicons.navigate, Routes.tractorNearby),
      if (owner) _Row((c) => c.t.planning.title, Ionicons.barChart, Routes.tractorPlanning),
      // OFFERS (disabled): no driver invites; a driver is on the owner's side.
      if (operator && !owner) _Row((c) => c.t.tractorJob.nearbyTitle, Ionicons.navigate, Routes.tractorNearby),
    ];

class _ServicesSheet extends ConsumerWidget {
  const _ServicesSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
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
              style: TextStyle(fontSize: AppFont.xl, fontWeight: FontWeight.w800, color: context.c.foreground),
            ),
          ),
          // Two tour targets: the "make something" rows, then the rest.
          TourTarget(
            id: 'services.create',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (var i = 0; i < 3; i++) _tile(context, _rows[i], first: i == 0)],
            ),
          ),
          QueryBuilder<TractorCatalog>(
            queryKey: const ['tractor-catalog'],
            fetch: TractorApi.catalog,
            builder: (context, q) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final r in _tractorRows(user?.isFarmer == true, user?.isTractorOwner == true, user?.isOperator == true, q.data?.enabled == true)) _tile(context, r),
              ],
            ),
          ),
          TourTarget(
            id: 'services.more',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (var i = 3; i < _rows.length; i++) _tile(context, _rows[i])],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, _Row row, {bool first = false}) => Pressable(
    pressedOpacity: 0.6,
    onPressed: () {
      final router = GoRouter.of(context);
      Navigator.of(context).pop();
      router.push(row.path);
    },
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        border: first ? null : Border(top: BorderSide(color: context.c.borderSoft)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: context.c.primarySoft, borderRadius: BorderRadius.circular(AppRadius.lg)),
            child: Icon(row.icon, size: 21, color: context.c.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              row.label(context),
              style: TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w600, color: context.c.foreground),
            ),
          ),
          Icon(Ionicons.chevronForward, size: 18, color: context.c.mutedSoft),
        ],
      ),
    ),
  );
}
