// Background life: ambient travelers for members, and the boot loader.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'kit.dart';
import 'pool.dart';

/// Mount once near the app root. Renders nothing most of the time; now and then
/// a traveler (tractor, bee, butterfly…) crosses the lower part of the screen,
/// then the next is scheduled. Touches pass straight through, except on the
/// critter itself: poke it and it reacts.
class AmbientDelights extends StatefulWidget {
  const AmbientDelights({super.key});
  @override
  State<AmbientDelights> createState() => _AmbientDelightsState();
}

class _AmbientDelightsState extends State<AmbientDelights> {
  // Left→right travelers skimming the bottom; the tractor drives along the very
  // bottom and the airborne ones are pushed down so they don't cross the middle.
  static const _travelers = <(String, double)>[
    ('TractorDriveBy', 0),
    ('Bee', 0.3),
    ('Butterfly', 0.26),
    ('Dragonfly', 0.3),
    ('Ladybug', 0.22),
    ('Drone', 0.36),
  ];
  // First appearance ~12s in (so a fresh session sees one), then one every 1.5–3 minutes.
  static const _firstMs = 12000, _gapMs = 90000, _gapJitterMs = 90000;

  final _rand = math.Random();
  Timer? _timer;
  int _id = 0;
  (DelightEntry, double)? _spawn;

  @override
  void initState() {
    super.initState();
    _timer = Timer(Duration(milliseconds: _firstMs + _rand.nextInt(10000)), _fire);
  }

  void _fire() {
    if (!mounted) return;
    final ready = [
      for (final (name, drop) in _travelers)
        if (delightNamed(name) case final d?) (d, drop),
    ];
    if (ready.isEmpty) return;
    setState(() {
      _id++;
      _spawn = ready[_rand.nextInt(ready.length)];
    });
  }

  void _done() {
    if (!mounted) return;
    setState(() => _spawn = null);
    _timer = Timer(Duration(milliseconds: _gapMs + _rand.nextInt(_gapJitterMs)), _fire);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = _spawn;
    // "Reduce motion": no travellers.
    if (s == null || MediaQuery.disableAnimationsOf(context)) return const SizedBox.shrink();
    return Transform.translate(
      offset: Offset(0, MediaQuery.sizeOf(context).height * s.$2),
      child: PokeableDelight(
        key: ValueKey(_id),
        kind: s.$1.name == 'TractorDriveBy' ? PokeKind.hop : PokeKind.zipAway,
        onGone: _done,
        // Decoration: its own paint layer, hidden from screen readers.
        child: RepaintBoundary(child: ExcludeSemantics(child: s.$1.build(onDone: _done))),
      ),
    );
  }
}

enum PokeKind { zipAway, hop }

/// Makes an ambient critter react to a tap: flyers get startled and zip up and
/// away with a spin (ending the pass early); the tractor does a happy hop and
/// carries on. Either way a few hearts pop out where it was touched.
class PokeableDelight extends StatefulWidget {
  const PokeableDelight({super.key, required this.kind, required this.onGone, required this.child});
  final PokeKind kind;
  final VoidCallback onGone;
  final Widget child;
  @override
  State<PokeableDelight> createState() => PokeableDelightState();
}

class PokeableDelightState extends State<PokeableDelight> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  Offset? _at;
  bool _poked = false;

  /// Whether the critter has been tapped (for tests).
  bool get poked => _poked;

  void _poke(TapDownDetails d) {
    if (_poked && widget.kind == PokeKind.zipAway) return;
    HapticFeedback.lightImpact();
    setState(() {
      _poked = true;
      _at = d.localPosition;
    });
    _c.forward(from: 0).whenComplete(() {
      if (mounted && widget.kind == PokeKind.zipAway) widget.onGone();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = _c.value;
        Matrix4 m = Matrix4.identity();
        if (_poked) {
          final origin = _at ?? Offset.zero;
          if (widget.kind == PokeKind.zipAway) {
            // A startled flinch, then accelerate up and away with a spin.
            final flinch = seq(t, const [(0, 0), (0.12, 1), (0.25, 0)]);
            final lift = t < 0.18 ? 0.0 : math.pow((t - 0.18) / 0.82, 2) * 900;
            m = Matrix4.identity()
              ..translateByDouble(origin.dx, origin.dy, 0, 1)
              ..translateByDouble(40 * t, -lift + flinch * 8, 0, 1)
              ..rotateZ(t < 0.18 ? 0 : (t - 0.18) * math.pi * 2.4)
              ..scaleByDouble(1 - 0.35 * t, 1 - 0.35 * t, 1, 1)
              ..translateByDouble(-origin.dx, -origin.dy, 0, 1);
          } else {
            // Happy hop: up, then squash on landing.
            final hop = seq(t, const [(0, 0), (0.35, -34), (0.6, 0), (0.72, -8), (0.85, 0)]);
            final impact = seq(t, const [(0.58, 0), (0.62, 1), (0.75, 0)]);
            final (sx, sy) = squash(impact, amount: 0.16);
            m = Matrix4.identity()
              ..translateByDouble(origin.dx, origin.dy, 0, 1)
              ..translateByDouble(0, hop, 0, 1)
              ..scaleByDouble(sx, sy, 1, 1)
              ..translateByDouble(-origin.dx, -origin.dy, 0, 1);
          }
        }
        // Hearts float up from the tap and fade.
        final hearts = <Widget>[
          if (_poked && _at != null && t < 1)
            for (var i = 0; i < 5; i++)
              Positioned(
                left: _at!.dx - 7 + (i - 2) * 12 + math.sin(t * 6 + i) * 4,
                top: _at!.dy - 7 - 70 * Curves.easeOut.transform(t) - i % 2 * 10,
                child: Opacity(
                  opacity: (1 - t).clamp(0.0, 1.0),
                  child: Transform.scale(scale: seq(t, [(0, 0.2), (0.25, 1.15), (0.45, 1)], curve: Curves.easeOut), child: HeartShape(size: 10.0 + i % 3 * 3)),
                ),
              ),
        ];
        return Stack(clipBehavior: Clip.none, children: [
          Transform(transform: m, child: child),
          ...hearts.map((h) => IgnorePointer(child: SizedBox.expand(child: Stack(clipBehavior: Clip.none, children: [h])))),
        ]);
      },
      // Only the critter's drawn shapes take taps; the rest of the screen
      // stays fully usable underneath.
      child: GestureDetector(
        behavior: HitTestBehavior.deferToChild,
        onTapDown: _poke,
        child: PokeScope(child: widget.child),
      ),
    );
  }
}

/// The boot screen's animation: a delight plays and, when it finishes, another
/// random one takes over for as long as the app is still loading. Never the
/// same one twice in a row (that reads as a stuck screen, not a loop).
class LoadingDelight extends StatefulWidget {
  const LoadingDelight({super.key});
  @override
  State<LoadingDelight> createState() => _LoadingDelightState();
}

class _LoadingDelightState extends State<LoadingDelight> {
  final _rand = math.Random();
  late int _pick = _rand.nextInt(kDelightPool.length);
  int _run = 0;

  void _next() {
    if (!mounted) return;
    setState(() {
      _run++;
      if (kDelightPool.length < 2) return;
      final roll = _rand.nextInt(kDelightPool.length - 1);
      _pick = roll >= _pick ? roll + 1 : roll;
    });
  }

  @override
  Widget build(BuildContext context) =>
      KeyedSubtree(key: ValueKey('$_pick-$_run'), child: kDelightPool[_pick].build(onDone: _next));
}
