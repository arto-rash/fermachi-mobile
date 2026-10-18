import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../core/i18n/locale.dart';
import '../core/query.dart';
import '../core/theme/tokens.dart';
import '../data/api.dart';
import '../data/models.g.dart';
import '../widgets/header_actions.dart';
import '../widgets/ui.dart';
import 'layout.dart';

/// The admin console's tabs: the work inbox, the two queues that need a
/// person (listings, support), search, and the rest. The first three carry
/// the count of work waiting, refreshed by realtime and a slow poll.
class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return QueryBuilder<AdminInboxCounts>(
      queryKey: const ['admin', 'inbox', 'counts'],
      fetch: AdminApi.inboxCounts,
      refetchInterval: kBadgePoll,
      builder: (context, q) {
        final counts = q.data;
        final tabs = <({IconData icon, String label, int count})>[
          (icon: Ionicons.fileTrayFullOutline, label: t.admin.tabs.inbox, count: counts?.total ?? 0),
          // MARKET (disabled): (icon: Ionicons.shieldCheckmarkOutline, label: t.admin.tabs.listings, count: counts?.listingsPending ?? 0),
          (icon: Ionicons.chatbubblesOutline, label: t.admin.tabs.support, count: counts?.supportAwaiting ?? 0),
          (icon: Ionicons.searchOutline, label: t.admin.tabs.lookup, count: 0),
          (icon: Ionicons.menuOutline, label: t.admin.tabs.more, count: 0),
        ];
        void go(int i) => shell.goBranch(i, initialLocation: i == shell.currentIndex);

        Widget icon(IconData i, int count, Color color) => Stack(clipBehavior: Clip.none, children: [
              Icon(i, size: 24, color: color),
              Positioned(top: -4, right: -8, child: CountBadge(count: count)),
            ]);

        if (context.isWide) {
          final c = context.c;
          return Scaffold(
            body: Row(children: [
              NavigationRail(
                backgroundColor: c.card,
                selectedIndex: shell.currentIndex,
                onDestinationSelected: go,
                labelType: NavigationRailLabelType.all,
                indicatorColor: c.primarySoft,
                selectedLabelTextStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.primary),
                unselectedLabelTextStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.muted),
                destinations: [
                  for (final (i, tab) in tabs.indexed)
                    NavigationRailDestination(
                      icon: icon(tab.icon, tab.count, i == shell.currentIndex ? c.primary : c.muted),
                      label: Text(tab.label),
                    ),
                ],
              ),
              VerticalDivider(width: 1, thickness: 1, color: c.border),
              Expanded(child: shell),
            ]),
          );
        }

        final bottom = MediaQuery.paddingOf(context).bottom;
        return Scaffold(
          body: shell,
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: context.c.card,
              border: Border(top: BorderSide(color: context.c.border, width: 0.5)),
            ),
            padding: EdgeInsets.only(bottom: bottom > 0 ? bottom - 6 : 6),
            child: SizedBox(
              height: 38 + MediaQuery.textScalerOf(context).scale(14),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (final (i, tab) in tabs.indexed)
                  Expanded(
                    child: Pressable(
                      pressedOpacity: 0.7,
                      semanticLabel: tab.count > 0 ? '${tab.label}, ${tab.count}' : tab.label,
                      selected: i == shell.currentIndex,
                      onPressed: () => go(i),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 7, bottom: 4),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          icon(tab.icon, tab.count, i == shell.currentIndex ? context.c.primary : context.c.muted),
                          const SizedBox(height: 2),
                          Text(
                            tab.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.2,
                              fontWeight: FontWeight.w600,
                              color: i == shell.currentIndex ? context.c.primary : context.c.muted,
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
        );
      },
    );
  }
}
