import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/onboarding.dart';
import '../../core/theme/tokens.dart';
import '../../widgets/intro_slides.dart';
import '../../app/routes.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> finish() async {
      introSeenThisSession = true;
      await ref.read(onboardingProvider.notifier).complete();
      // New users go to sign-up; it links to sign-in for returners.
      if (context.mounted) context.go(Routes.register);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: IntroSlides(onSkip: finish, onFinish: finish)),
    );
  }
}
