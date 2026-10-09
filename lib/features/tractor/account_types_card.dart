// Profile → Hesab növləri: which sides of Fermachi this account is on. Owner
// and operator need an admin's approval, so each shows where it stands and
// leads to its setup.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/api/api_error.dart';
import '../../core/auth.dart';
import '../../core/i18n/locale.dart';
import '../../core/theme/tokens.dart';
import '../../data/models.g.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/ui.dart';

class AccountTypesCard extends ConsumerStatefulWidget {
  const AccountTypesCard({super.key});
  @override
  ConsumerState<AccountTypesCard> createState() => _AccountTypesCardState();
}

class _AccountTypesCardState extends ConsumerState<AccountTypesCard> {
  String? _busy;

  Future<void> _toggle(User u, String flag, bool on) async {
    final t = context.t;
    final after = {
      'is_farmer': u.isFarmer ?? false,
      'is_seller': u.isSeller ?? false,
      'is_tractor_owner': u.isTractorOwner ?? false,
      'is_operator': u.isOperator ?? false,
      flag: on,
    };
    if (!after.values.contains(true)) {
      showToast(context, t.accountTypes.atLeastOne);
      return;
    }
    setState(() => _busy = flag);
    try {
      final next = await ref.read(authProvider.notifier).updateProfile({flag: on});
      if (!mounted || !on) return;
      // Switching on a side that needs approval goes straight to its setup.
      if (flag == 'is_tractor_owner' && next.ownerStatus != 'approved' && next.ownerStatus != 'pending') {
        unawaited(context.push(Routes.ownerSetup));
      } else if (flag == 'is_operator' && next.operatorStatus != 'approved' && next.operatorStatus != 'pending') {
        unawaited(context.push(Routes.operatorSetup));
      }
    } catch (e) {
      if (mounted) showToast(context, e is ApiError ? e.message : t.common.failed);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final u = ref.watch(authProvider).user;
    if (u == null) return const SizedBox.shrink();

    // An owner who drives their own tractor got the operator side with the
    // same form and review: one row, not two.
    final drivesSelf = (u.isTractorOwner ?? false) && (u.ownerProfile?.drivesSelf ?? false);

    Widget row(String flag, String title, String desc, bool on, {String? status, String? reason, String? setupRoute, String? note}) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
                MutedText(desc),
              ]),
            ),
            if (_busy == flag)
              const SizedBox(width: 48, height: 48, child: Center(child: AppSpinner(strokeWidth: 2)))
            else
              Switch.adaptive(value: on, onChanged: (v) => _toggle(u, flag, v)),
          ]),
          if (on && status != null && setupRoute != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Row(children: [
                _StatusBadge(status: status),
                const SizedBox(width: AppSpacing.sm),
                if (note != null) ...[MutedText(note), const SizedBox(width: AppSpacing.sm)],
                if (reason != null && status == 'rejected') Expanded(child: MutedText(t.accountTypes.reason(reason: reason), maxLines: 2)) else const Spacer(),
                TextLink(status == 'none' || status == 'rejected' ? t.accountTypes.complete : t.accountTypes.edit,
                    onPressed: () => context.push(setupRoute)),
              ]),
            ),
        ]),
      );
    }

    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SectionHeader(t.accountTypes.title),
        MutedText(t.accountTypes.hint),
        const SizedBox(height: AppSpacing.sm),
        row('is_farmer', t.auth.roleFarmer, t.auth.roleFarmerDesc, u.isFarmer ?? false),
        const Divider(height: AppSpacing.lg),
        row('is_seller', t.auth.roleSupplier, t.auth.roleSupplierDesc, u.isSeller ?? false),
        const Divider(height: AppSpacing.lg),
        row('is_tractor_owner', t.auth.roleOwner, t.auth.roleOwnerDesc, u.isTractorOwner ?? false,
            status: u.ownerStatus ?? 'none',
            reason: u.ownerRejectionReason,
            setupRoute: Routes.ownerSetup,
            note: drivesSelf ? t.accountTypes.drivesSelf : null),
        if (!drivesSelf) ...[
          const Divider(height: AppSpacing.lg),
          row('is_operator', t.auth.roleOperator, t.auth.roleOperatorDesc, u.isOperator ?? false,
              status: u.operatorStatus ?? 'none', reason: u.operatorRejectionReason, setupRoute: Routes.operatorSetup),
        ],
      ]),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final String status;
  @override
  Widget build(BuildContext context) {
    final a = context.t.accountTypes;
    return switch (status) {
      'approved' => AppBadge(a.statusApproved, tone: StatusTone.green),
      'pending' => AppBadge(a.statusPending, tone: StatusTone.amber),
      'rejected' => AppBadge(a.statusRejected, tone: StatusTone.red),
      _ => AppBadge(a.statusNone),
    };
  }
}
