// Full-screen coach-mark overlay. Mounted
// once above the router. It drives navigation itself (each step's route), then
// spotlights a measured target there; transitions slide the spotlight and lift
// the card in. Off-screen or missing targets degrade to a centred card.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';

import '../app/router.dart';
import '../core/auth.dart';
import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import '../core/tour.dart';
import 'ui.dart';

const _dim = Color(0xB80F1713); // rgba(15,23,19,0.72)
const _pad = 6.0; // breathing room around a spotlit target
const _cardSpace = 220.0;
// Retry while the target screen mounts and lays out. Starts at 0 so same-screen
// targets resolve on the next frame.
const _retryMs = [0, 140, 380, 680, 1000];
const _slide = Duration(milliseconds: 320);
const _fade = Duration(milliseconds: 220);

class TourOverlay extends ConsumerStatefulWidget {
  const TourOverlay({super.key});
  @override
  ConsumerState<TourOverlay> createState() => _TourOverlayState();
}

class _TourOverlayState extends ConsumerState<TourOverlay> {
  final _rootKey = GlobalKey();
  Rect? _rect;
  bool _hadRect = false;
  String? _lastRoute;
  int _gen = 0; // cancels stale measurements
  int _cardRun = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onStep(TourStep? step) {
    _timer?.cancel();
    final gen = ++_gen;
    if (step == null) {
      setState(() {
        _rect = null;
        _hadRect = false;
        _lastRoute = null;
      });
      return;
    }
    // Crossing to a new screen snaps the spotlight to the next target instead of
    // sliding across from the old screen's position.
    // The old ring goes at once, so it never lingers on the previous screen
    // while the next target is still being found.
    if (step.route != _lastRoute) {
      _lastRoute = step.route;
      _hadRect = false;
      setState(() => _rect = null);
      try {
        ref.read(routerProvider).go(step.route);
      } catch (_) {}
    }
    if (step.target == null) {
      _hadRect = false;
      _settle(null);
      return;
    }
    var attempt = 0;
    Future<void> tryMeasure() async {
      if (!mounted || gen != _gen) return;
      final r = await _measure(step.target!);
      if (!mounted || gen != _gen) return;
      if (r != null) return _settle(r);
      attempt++;
      if (attempt < _retryMs.length) {
        _timer = Timer(Duration(milliseconds: _retryMs[attempt]), tryMeasure);
      } else {
        _settle(null); // give up: centred explanation
      }
    }

    // First measure once the navigation or tab switch has laid out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || gen != _gen) return;
      WidgetsBinding.instance.endOfFrame.then((_) => tryMeasure());
    });
  }

  /// The target's rect in overlay coordinates, scrolled into the comfortable
  /// middle band first when it sits near an edge. Null when not on screen.
  Future<Rect?> _measure(String id) async {
    Rect? rectOf() {
      final ctx = TourTargets.of(id)?.currentContext;
      final box = ctx?.findRenderObject();
      final root = _rootKey.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize || root is! RenderBox) return null;
      final o = box.localToGlobal(Offset.zero, ancestor: root);
      return o & box.size;
    }

    var r = rectOf();
    if (r == null || r.isEmpty) return null;
    final h = (_rootKey.currentContext?.size?.height) ?? MediaQuery.sizeOf(context).height;
    if (r.top < h * 0.18 || r.bottom > h * 0.82) {
      final ctx = TourTargets.of(id)?.currentContext;
      if (ctx != null && Scrollable.maybeOf(ctx) != null) {
        await Scrollable.ensureVisible(ctx, alignment: 0.32, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
        await Future<void>.delayed(const Duration(milliseconds: 80));
        r = rectOf();
      }
    }
    if (r == null || r.bottom <= 8 || r.top >= h - 8) return null;
    return r;
  }

  void _settle(Rect? r) {
    if (!mounted) return;
    setState(() {
      _cardRun++;
      _rect = r;
    });
    // Arriving from a centred step or a new screen snaps; same-screen slides.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _hadRect = r != null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final tour = ref.watch(tourProvider);
    final signedIn = ref.watch(authProvider).signedIn;

    ref.listen(tourProvider.select((s) => s.stepIndex), (_, _) => _onStep(ref.read(tourProvider).step));
    // The tour belongs to a signed-in session: tear it down on sign-out.
    if (!signedIn && tour.running) {
      WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(tourProvider.notifier).reset());
    }

    final step = tour.step;
    if (step == null) return SizedBox.expand(key: _rootKey, child: const IgnorePointer(child: SizedBox.expand()));

    final size = MediaQuery.sizeOf(context);
    final safe = MediaQuery.paddingOf(context);
    final rect = _rect;
    final dur = _hadRect ? _slide : Duration.zero;
    const curve = Curves.easeInOutCubic;
    final isLast = tour.stepIndex >= kTourSteps.length - 1;

    // Place the card opposite the spotlight so it never covers the target; with
    // no room either side, centre it so the Next button stays visible.
    double? cardTop, cardBottom;
    var centred = rect == null;
    if (rect != null) {
      final above = rect.top - safe.top, below = size.height - safe.bottom - rect.bottom;
      if (above < _cardSpace && below < _cardSpace) {
        centred = true;
      } else if (below >= above) {
        cardTop = rect.bottom + 14;
      } else {
        cardBottom = size.height - rect.top + 14;
      }
    }

    final hole = rect?.inflate(_pad);
    Widget dimBox({double? left, double? top, double? right, double? bottom, double? width, double? height}) => AnimatedPositioned(
          duration: dur,
          curve: curve,
          left: left,
          top: top,
          right: right,
          bottom: bottom,
          width: width,
          height: height,
          child: const ColoredBox(color: _dim),
        );

    final card = TweenAnimationBuilder<double>(
      key: ValueKey(_cardRun),
      tween: Tween(begin: 8, end: 0),
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      builder: (_, dy, child) => Transform.translate(offset: Offset(0, dy), child: child),
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
            boxShadow: const [BoxShadow(color: Color(0x2E000000), blurRadius: 14, offset: Offset(0, 6))],
          ),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.tr(step.titleKey), style: const TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w800, color: AppColors.foreground)),
            const SizedBox(height: AppSpacing.sm),
            Text(t.tr(step.bodyKey), style: const TextStyle(fontSize: AppFont.sm, color: AppColors.muted, height: 1.45)),
            const SizedBox(height: AppSpacing.sm),
            Wrap(spacing: 5, runSpacing: 5, children: [
              for (var i = 0; i < kTourSteps.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: i == tour.stepIndex ? 16 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == tour.stepIndex ? AppColors.primary : AppColors.border,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ]),
            const SizedBox(height: AppSpacing.md),
            Row(children: [
              if (!isLast)
                TextLink(t.tour.skip, bold: false, style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600, fontSize: AppFont.sm), onPressed: ref.read(tourProvider.notifier).skip),
              const Spacer(),
              AppButton(
                isLast ? t.tour.done : t.tour.next,
                icon: isLast ? Ionicons.checkmark : Ionicons.chevronForward,
                onPressed: ref.read(tourProvider.notifier).next,
              ),
            ]),
          ]),
        ),
      ),
    );

    return SizedBox.expand(
      key: _rootKey,
      child: Stack(children: [
        // Full-screen dim for centred steps (also swallows taps on the app).
        Positioned.fill(
          child: AnimatedOpacity(
            opacity: hole == null ? 1 : 0,
            duration: _fade,
            child: const ColoredBox(color: _dim),
          ),
        ),
        // Spotlight: four dims around the hole, then a ring. The hole itself
        // lets taps through to the real control, as in RN.
        if (hole != null) ...[
          dimBox(left: 0, right: 0, top: 0, height: hole.top.clamp(0, size.height)),
          dimBox(left: 0, right: 0, top: hole.bottom, bottom: 0),
          dimBox(left: 0, top: hole.top, width: hole.left.clamp(0, size.width), height: hole.height),
          dimBox(left: hole.right, right: 0, top: hole.top, height: hole.height),
          AnimatedPositioned(
            duration: dur,
            curve: curve,
            left: hole.left,
            top: hole.top,
            width: hole.width,
            height: hole.height,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  // A round target (the "+" button) gets a round ring.
                  borderRadius: BorderRadius.circular((hole.width - hole.height).abs() < 4 ? hole.shortestSide / 2 : AppRadius.md),
                  border: Border.all(color: AppColors.primary, width: 2),
                ),
              ),
            ),
          ),
        ],
        if (centred)
          Positioned.fill(
            child: Center(child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg), child: card)),
          )
        else
          Positioned(left: AppSpacing.lg, right: AppSpacing.lg, top: cardTop, bottom: cardBottom, child: card),
      ]),
    );
  }
}
