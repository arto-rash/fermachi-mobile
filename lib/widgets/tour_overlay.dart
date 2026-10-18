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
import 'services_sheet.dart';
import 'ui.dart';

const _dim = Color(0xB814180E); // rgba(20,24,14,0.72)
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
      closeServicesSheet();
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
    // The "+" menu is open only on its own steps.
    var sheetOpening = false;
    if (step.action != TourAction.servicesSheet) {
      closeServicesSheet();
    }
    if (step.route != _lastRoute) {
      _lastRoute = step.route;
      _hadRect = false;
      setState(() => _rect = null);
      try {
        ref.read(routerProvider).go(step.route);
      } catch (_) {}
    }
    if (step.action == TourAction.servicesSheet && !servicesSheetOpen) {
      final nav = ref.read(routerProvider).routerDelegate.navigatorKey.currentContext;
      if (nav != null) {
        showServicesSheet(nav);
        sheetOpening = true;
        _hadRect = false; // snap into the sheet rather than slide up from "+"
      }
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
      // Optional steps give up quickly: their target is simply not there
      // (no weather without location, no WhatsApp number).
      final retries = step.optional ? 3 : _retryMs.length;
      if (attempt < retries) {
        _timer = Timer(Duration(milliseconds: _retryMs[attempt]), tryMeasure);
      } else if (step.optional) {
        ref.read(tourProvider.notifier).next(); // skip it silently
      } else {
        _settle(null); // give up: centred explanation
      }
    }

    // First measure once the navigation or tab switch has laid out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || gen != _gen) return;
      // Measuring mid-slide would catch the sheet on its way up.
      if (sheetOpening) {
        _timer = Timer(const Duration(milliseconds: 320), tryMeasure);
      } else {
        WidgetsBinding.instance.endOfFrame.then((_) => tryMeasure());
      }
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
            color: context.c.card,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: context.c.border),
            boxShadow: const [BoxShadow(color: Color(0x2E000000), blurRadius: 14, offset: Offset(0, 6))],
          ),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Text(t.tr(step.titleKey), style: displayStyle(size: AppFont.lg, weight: FontWeight.w700, color: context.c.foreground)),
              ),
              const SizedBox(width: AppSpacing.sm),
              // Progress: "5 / 21" reads better than 21 dots.
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text('${tour.stepIndex + 1} / ${kTourSteps.length}',
                    style: TextStyle(fontSize: AppFont.xs, fontWeight: FontWeight.w700, color: context.c.mutedSoft, fontFeatures: const [FontFeature.tabularFigures()])),
              ),
            ]),
            const SizedBox(height: AppSpacing.sm),
            Text(t.tr(step.bodyKey), style: TextStyle(fontSize: AppFont.sm, color: context.c.muted, height: 1.45)),
            const SizedBox(height: AppSpacing.md),
            Row(children: [
              if (!isLast)
                TextLink(t.tour.skip, bold: false, style: TextStyle(color: context.c.muted, fontWeight: FontWeight.w600, fontSize: AppFont.sm), onPressed: ref.read(tourProvider.notifier).skip),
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
          child: IgnorePointer(
            ignoring: hole != null, // the spotlight layer handles taps then
            child: AnimatedOpacity(
              opacity: hole == null ? 1 : 0,
              duration: _fade,
              child: const ColoredBox(color: _dim),
            ),
          ),
        ),
        // Spotlight: one dim with the target cut out (round for round
        // targets), then a ring. The hole lets taps through to the control.
        if (hole != null)
          Positioned.fill(
            child: TweenAnimationBuilder<Rect?>(
              tween: RectTween(end: hole),
              duration: dur,
              curve: curve,
              builder: (_, r, _) => CustomPaint(painter: _Spotlight(r ?? hole)),
            ),
          ),
        if (centred)
          Positioned.fill(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                // On a tablet the card stays phone-sized, centred.
                child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: card),
              ),
            ),
          )
        else
          Positioned(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: cardTop,
            bottom: cardBottom,
            child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: card)),
          ),
      ]),
    );
  }
}

/// The dim layer with the spotlit target cut out, plus its ring.
class _Spotlight extends CustomPainter {
  _Spotlight(this.hole);
  final Rect hole;

  RRect get _shape {
    final round = (hole.width - hole.height).abs() < 4;
    return RRect.fromRectAndRadius(hole, Radius.circular(round ? hole.shortestSide / 2 : AppRadius.md));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final shape = _shape;
    final dim = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(shape);
    canvas.drawPath(dim, Paint()..color = _dim);
    canvas.drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.accent, // wheat reads on the dim in both appearances
    );
  }

  // Taps inside the hole reach the real control; the dim swallows the rest.
  @override
  bool? hitTest(Offset position) => !_shape.contains(position);

  @override
  bool shouldRepaint(_Spotlight old) => old.hole != hole;
}
