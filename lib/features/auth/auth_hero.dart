import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/tokens.dart';
import '../../widgets/logo_mark.dart';

/// The green hero canvas shared by the auth screens.
class AuthHero extends StatelessWidget {
  const AuthHero({super.key, required this.subtitle});
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    // Light status-bar icons on the green.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(AppSpacing.xl, top + AppSpacing.xxl, AppSpacing.xl, 44 + AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.primary, // brand green header, both appearances
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
        child: Column(
          children: [
            const LogoMark(size: 52, reversed: true),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Fermachi',
              style: TextStyle(fontSize: AppFont.xxl, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.4),
            ),
            const SizedBox(height: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: AppFont.sm, color: Colors.white.withValues(alpha: 0.8)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// RN `FadeInDown.duration(320)`: fades in while sliding down into place.
class FadeInDown extends StatelessWidget {
  const FadeInDown({super.key, required this.child, this.duration = const Duration(milliseconds: 320), this.delay = Duration.zero});
  final Widget child;
  final Duration duration;
  final Duration delay;

  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? child // "Reduce motion": just show it.
      : TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: duration + delay,
    curve: Interval(delay.inMilliseconds / (duration + delay).inMilliseconds, 1, curve: Curves.easeOut),
    builder: (_, v, child) => Opacity(
      opacity: v,
      child: Transform.translate(offset: Offset(0, (1 - v) * -16), child: child),
    ),
    child: child,
  );
}
