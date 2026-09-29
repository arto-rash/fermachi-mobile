// Wizard chrome shared by sign-up, ordering and create-listing: dot progress
// on top, one decision per screen, a big Continue bar below. Port of
// components/Stepper.tsx.

import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import '../features/auth/auth_hero.dart';
import 'ui.dart';

class StepDots extends StatelessWidget {
  const StepDots({super.key, required this.step, required this.total, this.onJump});

  /// 1-based current step.
  final int step;
  final int total;

  /// When set (edit mode), dots are tappable to jump.
  final ValueChanged<int>? onJump;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0)
              Container(
                width: 26,
                height: 3,
                decoration: BoxDecoration(
                  color: i + 1 <= step ? AppColors.primary : AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            Builder(builder: (_) {
              final n = i + 1;
              final done = n < step, current = n == step;
              return Pressable(
                onPressed: onJump == null ? null : () => onJump!(n),
                child: Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: done ? AppColors.primary : current ? AppColors.primarySoft : AppColors.borderSoft,
                    shape: BoxShape.circle,
                    border: current ? Border.all(color: AppColors.primary, width: 2) : null,
                  ),
                  child: done
                      ? const Icon(Ionicons.checkmark, size: 16, color: Colors.white)
                      : Text('$n',
                          style: TextStyle(
                              fontSize: AppFont.sm,
                              fontWeight: FontWeight.w800,
                              color: current ? AppColors.primary : AppColors.muted)),
                ),
              );
            }),
          ],
        ]),
      );
}

class StepTitle extends StatelessWidget {
  const StepTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(fontSize: AppFont.xl, fontWeight: FontWeight.w800, color: AppColors.foreground, letterSpacing: -0.3));
}

/// Each step slides in gently when it appears; children spaced by 16.
class StepPane extends StatelessWidget {
  const StepPane({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => FadeInDown(
        duration: const Duration(milliseconds: 280),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: AppSpacing.lg), children[i]],
        ]),
      );
}

/// Bottom bar: Back (optional) + one big primary action. Sits above the
/// keyboard (Scaffold resizes the body around it).
class WizardBar extends StatelessWidget {
  const WizardBar({super.key, this.onBack, required this.nextLabel, this.nextIcon, required this.onNext, this.nextDisabled = false, this.nextLoading = false});
  final VoidCallback? onBack;
  final String nextLabel;
  final IconData? nextIcon;
  final VoidCallback onNext;
  final bool nextDisabled, nextLoading;

  @override
  Widget build(BuildContext context) {
    final kb = MediaQuery.viewInsetsOf(context).bottom;
    final safe = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, (kb > 0 ? 0 : safe) + AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(children: [
        if (onBack != null) ...[
          AppButton(context.t.common.back, icon: Ionicons.chevronBack, variant: ButtonVariant.outline, onPressed: onBack),
          const SizedBox(width: AppSpacing.sm),
        ],
        Expanded(
          child: AppButton(nextLabel, icon: nextIcon, full: true, loading: nextLoading, onPressed: nextDisabled ? null : onNext),
        ),
      ]),
    );
  }
}

/// One line of a confirmation summary: icon, label, value.
class SummaryRow extends StatelessWidget {
  const SummaryRow({super.key, required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, size: 16, color: AppColors.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          SizedBox(width: 92, child: Text(label, style: const TextStyle(fontSize: AppFont.sm, color: AppColors.muted))),
          Expanded(
            child: Text(value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w600, color: AppColors.foreground)),
          ),
        ]),
      );
}
