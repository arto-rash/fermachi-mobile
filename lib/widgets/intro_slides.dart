import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import 'ui.dart';

/// The swipeable first-run slides, shared by onboarding and the demo.
class IntroSlides extends StatefulWidget {
  const IntroSlides({super.key, required this.onSkip, required this.onFinish, this.finishLabel});
  final VoidCallback onSkip;
  final VoidCallback onFinish;
  final String? finishLabel;

  @override
  State<IntroSlides> createState() => _IntroSlidesState();
}

class _IntroSlidesState extends State<IntroSlides> {
  final _pc = PageController();
  int _index = 0;

  static const _icons = [Ionicons.storefrontOutline, Ionicons.constructOutline, Ionicons.cashOutline, Ionicons.sparklesOutline];

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final slides = [
      (t.onboarding.s1Title, t.onboarding.s1Body),
      (t.onboarding.s2Title, t.onboarding.s2Body),
      (t.onboarding.s3Title, t.onboarding.s3Body),
      (t.onboarding.s4Title, t.onboarding.s4Body),
    ];
    final isLast = _index >= slides.length - 1;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
        child: Align(
          alignment: Alignment.centerRight,
          child: Pressable(
            onPressed: widget.onSkip,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Text(t.onboarding.skip,
                  style: const TextStyle(color: AppColors.muted, fontSize: AppFont.md, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ),
      Expanded(
        child: PageView.builder(
          controller: _pc,
          itemCount: slides.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (_, i) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(
                width: 132,
                height: 132,
                decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
                child: Icon(_icons[i], size: 60, color: AppColors.primary),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(slides[i].$1,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: AppFont.xxl, fontWeight: FontWeight.w800, color: AppColors.foreground)),
              const SizedBox(height: AppSpacing.lg),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Text(slides[i].$2,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: AppFont.md, color: AppColors.muted, height: 22 / 16)),
              ),
            ]),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < slides.length; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == _index ? 22 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == _index ? AppColors.primary : AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
        child: AppButton(
          isLast ? (widget.finishLabel ?? t.onboarding.getStarted) : t.onboarding.next,
          icon: isLast ? Ionicons.chevronForward : null,
          full: true,
          onPressed: () {
            if (isLast) {
              widget.onFinish();
            } else {
              _pc.animateToPage(_index + 1, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
            }
          },
        ),
      ),
    ]);
  }
}
