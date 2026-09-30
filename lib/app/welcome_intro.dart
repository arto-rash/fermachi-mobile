import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/auth.dart';
import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import '../core/tour.dart';
import '../widgets/intro_slides.dart';

/// Replays the intro slides once right after a new account is created, above
/// everything (the home tab the gate just landed on).
class WelcomeIntro extends ConsumerWidget {
  const WelcomeIntro({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final pending = ref.watch(tourProvider).welcomePending;
    if (user == null || !pending) return const SizedBox.shrink();
    final end = ref.read(tourProvider.notifier).endWelcome;
    return Positioned.fill(
      child: Material(
        color: context.c.background,
        child: SafeArea(child: IntroSlides(onSkip: end, onFinish: end, finishLabel: context.t.tour.welcomeStart)),
      ),
    );
  }
}
