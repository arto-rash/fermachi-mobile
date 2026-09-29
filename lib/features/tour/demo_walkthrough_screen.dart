// Read-only demo of the first-run experience (intro slides + sign-up form) for
// a signed-in user. Touches no auth state or onboarding flags. Port of
// app/demo-walkthrough.tsx.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/i18n/locale.dart';
import '../../core/theme/tokens.dart';
import '../../widgets/intro_slides.dart';
import '../../widgets/logo_mark.dart';
import '../../widgets/ui.dart';

class DemoWalkthroughScreen extends StatefulWidget {
  const DemoWalkthroughScreen({super.key});
  @override
  State<DemoWalkthroughScreen> createState() => _DemoWalkthroughScreenState();
}

class _DemoWalkthroughScreenState extends State<DemoWalkthroughScreen> {
  bool _signup = false;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    void close() => context.pop();
    Widget field(String label, String placeholder, {bool obscure = false}) =>
        AppField(label: label, placeholder: placeholder, enabled: false, obscure: obscure);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: !_signup
            ? IntroSlides(onSkip: close, onFinish: () => setState(() => _signup = true), finishLabel: t.tour.demoSeeSignup)
            : ListView(padding: const EdgeInsets.all(AppSpacing.xl), children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Pressable(
                    onPressed: close,
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Ionicons.chevronBack, size: 20, color: AppColors.muted),
                      const SizedBox(width: 4),
                      MutedText(t.tour.demoClose),
                    ]),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const Align(alignment: Alignment.centerLeft, child: LogoMark(size: 44)),
                const SizedBox(height: AppSpacing.lg),
                Text(t.tour.demoSignupTitle, style: const TextStyle(fontSize: AppFont.xl, fontWeight: FontWeight.w800, color: AppColors.foreground)),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(AppRadius.md)),
                  child: Row(children: [
                    const Icon(Ionicons.informationCircleOutline, size: 18, color: AppColors.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text(t.tour.demoSignupNote, style: const TextStyle(color: AppColors.primary, fontSize: AppFont.sm, fontWeight: FontWeight.w600))),
                  ]),
                ),
                const SizedBox(height: AppSpacing.lg),
                // Static preview of the real sign-up form (non-editable).
                AppCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    field(t.auth.fullName, 'Aysel Məmmədova'),
                    const SizedBox(height: AppSpacing.md),
                    field(t.auth.phone, '+994 50 123 45 67'),
                    const SizedBox(height: AppSpacing.md),
                    field(t.auth.password, '••••••••', obscure: true),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(t.auth.createAccount, full: true, onPressed: () {}),
                    const SizedBox(height: AppSpacing.md),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      MutedText(t.auth.alreadyHaveAccount),
                      const SizedBox(width: 6),
                      TextLink(t.auth.signIn, onPressed: close),
                    ]),
                  ]),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(t.tour.demoClose, variant: ButtonVariant.outline, full: true, onPressed: close),
              ]),
      ),
    );
  }
}
