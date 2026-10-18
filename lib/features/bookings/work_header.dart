import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../app/routes.dart';
import '../../core/auth.dart';
import '../../core/i18n/locale.dart';
import '../../core/theme/tokens.dart';
import '../../widgets/chips.dart';
import '../../widgets/ui.dart';

/// The two halves of the İşlərim tab.
enum WorkTab { orders, listings }

/// Top of İşlərim: a Sifarişlərim | Elanlarım switch, and for tractor owners
/// and operators their shortcuts (nearby jobs, planning, invites; the same
/// rules as the services sheet).
class WorkHeader extends ConsumerWidget {
  const WorkHeader({super.key, required this.current});
  final WorkTab current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final user = ref.watch(authProvider).user;
    final owner = user?.isTractorOwner == true;
    final operator = user?.isOperator == true;
    final shortcuts = <(String, IconData, String)>[
      if (owner) (t.tractorJob.nearbyTitle, Ionicons.navigateOutline, Routes.tractorNearby),
      if (operator) (t.tractorJob.invitesTitle, Ionicons.mailOutline, Routes.tractorInvites),
      if (owner) (t.planning.title, Ionicons.barChartOutline, Routes.tractorPlanning),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
          child: SegmentedPills<WorkTab>(
            options: [
              (value: WorkTab.orders, label: t.tabs.orders, icon: Ionicons.receiptOutline),
              (value: WorkTab.listings, label: t.tabs.listings, icon: Ionicons.pricetagsOutline),
            ],
            value: current,
            onChanged: (v) {
              if (v != current) context.go(v == WorkTab.orders ? Routes.bookings : Routes.myListings);
            },
          ),
        ),
        if (shortcuts.isNotEmpty)
          SizedBox(
            height: MediaQuery.textScalerOf(context).scale(48) + AppSpacing.xs * 2,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
              children: [
                for (final s in shortcuts)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: Pill(s.$1, icon: s.$2, active: false, onPressed: () => context.push(s.$3)),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
