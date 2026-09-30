import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import '../widgets/header_actions.dart';
import '../widgets/services_sheet.dart';
import '../widgets/ui.dart';
import '../core/tour.dart';
import 'layout.dart';

/// The tab layout: Home, Listings, the raised "+", Orders, Profile.
///
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final bottom = MediaQuery.paddingOf(context).bottom;
    Widget item(int branch, IconData icon, String label) {
      final active = shell.currentIndex == branch;
      final color = active ? context.c.primary : context.c.muted;
      return Expanded(
        child: Pressable(
          pressedOpacity: 0.7,
          semanticLabel: label,
          selected: active,
          onPressed: () => shell.goBranch(branch, initialLocation: branch == shell.currentIndex),
          child: Padding(
            padding: const EdgeInsets.only(top: 7, bottom: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 24, color: color),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, height: 1.2, fontWeight: FontWeight.w600, color: color),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Tablets and wide windows: a navigation rail on the left, "+" on top.
    if (context.isWide) {
      final c = context.c;
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              backgroundColor: c.card,
              selectedIndex: shell.currentIndex,
              onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
              labelType: NavigationRailLabelType.all,
              indicatorColor: c.primarySoft,
              selectedIconTheme: IconThemeData(color: c.primary),
              unselectedIconTheme: IconThemeData(color: c.muted),
              selectedLabelTextStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.primary),
              unselectedLabelTextStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.muted),
              leading: const Padding(padding: EdgeInsets.only(top: 8, bottom: 16), child: _CreateButton(raised: false)),
              destinations: [
                NavigationRailDestination(icon: const Icon(Ionicons.homeOutline), label: Text(t.tabs.home)),
                NavigationRailDestination(icon: const Icon(Ionicons.pricetagsOutline), label: Text(t.tabs.listings)),
                NavigationRailDestination(icon: const Icon(Ionicons.receiptOutline), label: Text(t.tabs.orders)),
                NavigationRailDestination(icon: const Icon(Ionicons.personCircleOutline), label: Text(t.tabs.profile)),
              ],
            ),
            VerticalDivider(width: 1, thickness: 1, color: c.border),
            Expanded(child: shell),
          ],
        ),
      );
    }

    return Scaffold(
      body: shell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: context.c.card,
          border: Border(top: BorderSide(color: context.c.border, width: 0.5)),
        ),
        padding: EdgeInsets.only(bottom: bottom > 0 ? bottom - 6 : 6),
        // Grows with the label when system text is large.
        child: SizedBox(
          height: 38 + MediaQuery.textScalerOf(context).scale(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              item(0, Ionicons.homeOutline, t.tabs.home),
              item(1, Ionicons.pricetagsOutline, t.tabs.listings),
              const Expanded(child: _CreateButton()),
              item(2, Ionicons.receiptOutline, t.tabs.orders),
              item(3, Ionicons.personCircleOutline, t.tabs.profile),
            ],
          ),
        ),
      ),
    );
  }
}

/// The big raised "+" — opens the services sheet; rotates to × while open.
class _CreateButton extends StatefulWidget {
  const _CreateButton({this.raised = true});

  /// Raised out of the bottom bar (phones); flat at the top of the rail.
  final bool raised;
  @override
  State<_CreateButton> createState() => _CreateButtonState();
}

class _CreateButtonState extends State<_CreateButton> {
  bool _open = false;
  @override
  Widget build(BuildContext context) {
    final button = Pressable(
      semanticLabel: context.t.tabs.create,
      pressedScale: 0.92,
      pressedOpacity: 1,
      onPressed: () async {
        setState(() => _open = true);
        await showServicesSheet(context);
        if (mounted) setState(() => _open = false);
      },
      child: AnimatedRotation(
        turns: _open ? 0.125 : 0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        // Sized to the circle itself (the tab cell is wider), so the tour's
        // ring and cut-out are round.
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: 1,
          child: TourTarget(
            id: 'create',
            child: Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: context.c.primary,
                shape: BoxShape.circle,
                border: Border.all(color: context.c.card, width: 4),
                boxShadow: AppShadow.primary,
              ),
              child: Icon(Ionicons.add, size: 32, color: context.c.primaryForeground),
            ),
          ),
        ),
      ),
    );
    if (!widget.raised) return button;
    return OverflowBox(
      maxHeight: 90,
      alignment: Alignment.topCenter,
      child: Transform.translate(offset: const Offset(0, -20), child: button),
    );
  }
}

/// Header used by tab screens: title + messages/notifications actions.
class TabScaffold extends StatelessWidget {
  const TabScaffold({super.key, required this.title, required this.body, this.whatsapp = false, this.floating, this.readingWidth = false});
  final String title;
  final Widget body;
  final bool whatsapp;
  final Widget? floating;

  /// Centre the body at a reading width on tablets (lists, forms).
  final bool readingWidth;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      centerTitle: false,
      titleTextStyle: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: context.c.foreground),
      actions: tabHeaderActions(whatsapp: whatsapp),
    ),
    body: Builder(
      builder: (context) {
        final content = readingWidth ? ContentWidth(child: body) : body;
        return floating == null
            ? content
            : Stack(
                children: [
                  Positioned.fill(child: content),
                  floating!,
                ],
              );
      },
    ),
  );
}
