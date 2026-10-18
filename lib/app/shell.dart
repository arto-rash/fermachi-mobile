import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import '../widgets/header_actions.dart';
import '../widgets/ui.dart';
import '../core/tour.dart';
import 'layout.dart';

/// The tab layout (KISS, tractor sharing): Əsas, İşlərim, Mesajlar, Profil.
/// No "+": each role's next step lives on Əsas.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final tabs = <(IconData, IconData, String)>[
      (Ionicons.homeOutline, Ionicons.home, t.tabs.home),
      (Ionicons.clipboardOutline, Ionicons.clipboard, t.tabs.jobs),
      (Ionicons.chatbubblesOutline, Ionicons.chatbubbles, t.tabs.messages),
      (Ionicons.personOutline, Ionicons.person, t.tabs.profile),
    ];
    void go(int i) => shell.goBranch(i, initialLocation: i == shell.currentIndex);
    Widget icon(int i, Color color) {
      final active = shell.currentIndex == i;
      final base = Icon(active ? tabs[i].$2 : tabs[i].$1, size: 24, color: color);
      // Unread messages on the Mesajlar tab.
      if (i != 2) return base;
      return Stack(clipBehavior: Clip.none, children: [base, const Positioned(top: -4, right: -8, child: UnreadMessagesBadge())]);
    }

    Widget item(int i) {
      final active = shell.currentIndex == i;
      final color = active ? context.c.primary : context.c.muted;
      return Expanded(
        child: TourTarget(
          id: 'tab.$i',
          child: Pressable(
            pressedOpacity: 0.7,
            semanticLabel: tabs[i].$3,
            selected: active,
            onPressed: () => go(i),
            child: Padding(
              padding: const EdgeInsets.only(top: 7, bottom: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  icon(i, color),
                  const SizedBox(height: 2),
                  Text(
                    tabs[i].$3,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, height: 1.2, fontWeight: active ? FontWeight.w800 : FontWeight.w600, color: color),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Tablets and wide windows: a navigation rail on the left.
    if (context.isWide) {
      final c = context.c;
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              backgroundColor: c.card,
              selectedIndex: shell.currentIndex,
              onDestinationSelected: go,
              labelType: NavigationRailLabelType.all,
              indicatorColor: c.primarySoft,
              selectedIconTheme: IconThemeData(color: c.primary),
              unselectedIconTheme: IconThemeData(color: c.muted),
              selectedLabelTextStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.primary),
              unselectedLabelTextStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.muted),
              destinations: [
                for (final (i, tab) in tabs.indexed)
                  NavigationRailDestination(icon: icon(i, shell.currentIndex == i ? c.primary : c.muted), label: Text(tab.$3)),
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
            children: [for (var i = 0; i < tabs.length; i++) item(i)],
          ),
        ),
      ),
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
