// Profile → Rolum: the account's one role (Fermer, Traktor sahibi, Sürücü).
// Owner and driver need an admin's approval, so it shows where that stands
// and leads to the setup.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../app/routes.dart';
import '../../core/api/api_error.dart';
import '../../core/auth.dart';
import '../../core/i18n/locale.dart';
import '../../core/i18n/strings.g.dart';
import '../../core/photos.dart';
import '../../core/role.dart';
import '../../core/theme/tokens.dart';
import '../../data/models.g.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/ui.dart';

/// Profil → Rolum (KISS): one role per account. Shows it, where its approval
/// stands, and "Dəyiş" to switch to another of the three.
class AccountTypesCard extends ConsumerStatefulWidget {
  const AccountTypesCard({super.key});
  @override
  ConsumerState<AccountTypesCard> createState() => _AccountTypesCardState();
}

/// Title, line and photo for each role.
(String, String, String) roleLook(Translations t, AppRole r) => switch (r) {
      AppRole.farmer => (t.kiss.roleFarmer, t.kiss.roleFarmerDesc, Photos.hands),
      AppRole.owner => (t.kiss.roleOwner, t.kiss.roleOwnerDesc, Photos.plough),
      AppRole.driver => (t.kiss.roleDriver, t.kiss.roleDriverDesc, Photos.cab),
    };

class _AccountTypesCardState extends ConsumerState<AccountTypesCard> {
  bool _busy = false;

  Future<void> _change(User u) async {
    final t = context.t;
    final current = roleOf(u);
    final next = await showModalBottomSheet<AppRole>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(t.kiss.roleQuestion, style: ctx.tt.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: AppSpacing.md),
            for (final r in AppRole.values)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: RoleChoice(role: r, on: r == current, onPressed: () => Navigator.of(ctx).pop(r)),
              ),
          ]),
        ),
      ),
    );
    if (next == null || next == current || !mounted) return;
    final ok = await showConfirm(context, title: t.kiss.switchRoleTitle, message: t.kiss.switchRoleBody, confirmLabel: t.kiss.change);
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      final after = await ref.read(authProvider.notifier).updateProfile(roleBody(next));
      if (!mounted) return;
      // A side that needs approval opens its setup straight away.
      if (next == AppRole.owner && (after.ownerStatus ?? 'none') == 'none') {
        unawaited(context.push(Routes.ownerSetup));
      } else if (next == AppRole.driver && (after.operatorStatus ?? 'none') == 'none') {
        unawaited(context.push(Routes.operatorSetup));
      }
    } catch (e) {
      if (mounted) showToast(context, e is ApiError ? e.message : t.common.failed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final u = ref.watch(authProvider).user;
    if (u == null) return const SizedBox.shrink();
    final role = roleOf(u);
    final (title, desc, photo) = roleLook(t, role);
    final status = roleStatus(u);
    final setup = role == AppRole.owner ? Routes.ownerSetup : Routes.operatorSetup;
    final reason = role == AppRole.owner ? u.ownerRejectionReason : u.operatorRejectionReason;
    final drivesSelf = role == AppRole.owner && (u.ownerProfile?.drivesSelf ?? false);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(photo, width: 52, height: 52, fit: BoxFit.cover, cacheWidth: 156),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: context.c.foreground)),
              Text(drivesSelf ? '$desc · ${t.accountTypes.drivesSelf}' : desc, style: TextStyle(fontSize: 13, color: context.c.muted)),
            ]),
          ),
          if (_busy)
            const SizedBox(width: 48, height: 48, child: Center(child: AppSpinner(strokeWidth: 2)))
          else
            TextLink(t.kiss.change, onPressed: () => _change(u)),
        ]),
        if (role != AppRole.farmer) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(children: [
            _StatusBadge(status: status),
            const SizedBox(width: AppSpacing.sm),
            if (reason != null && status == 'rejected') Expanded(child: MutedText(t.accountTypes.reason(reason: reason), maxLines: 2)) else const Spacer(),
            TextLink(status == 'none' || status == 'rejected' ? t.accountTypes.complete : t.accountTypes.edit, onPressed: () => context.push(setup)),
          ]),
        ],
      ]),
    );
  }
}

/// One of the three roles as a big tappable card (sign-up, Profil).
class RoleChoice extends StatelessWidget {
  const RoleChoice({super.key, required this.role, required this.on, required this.onPressed});
  final AppRole role;
  final bool on;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    final (title, desc, photo) = roleLook(context.t, role);
    final k = context.c;
    return Pressable(
      onPressed: onPressed,
      selected: on,
      semanticLabel: '$title, $desc',
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: on ? k.primarySoft : k.card,
          border: Border.all(color: on ? k.primary : k.border, width: 2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(photo, width: 60, height: 60, fit: BoxFit.cover, cacheWidth: 180),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: k.foreground)),
              const SizedBox(height: 2),
              Text(desc, style: TextStyle(fontSize: 14, color: k.muted)),
            ]),
          ),
          Icon(on ? Ionicons.checkmarkCircle : Ionicons.ellipseOutline, size: 26, color: on ? k.primary : k.border),
        ]),
      ),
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
      'approved' => Tag(a.statusApproved, tone: TagTone.ok),
      'pending' => Tag(a.statusPending, tone: TagTone.warn),
      'rejected' => Tag(a.statusRejected, tone: TagTone.warn),
      _ => Tag(a.statusNone),
    };
  }
}
