// Background life (RN components/AmbientDelights.tsx + LoadingDelight.tsx).

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'pool.dart';

/// Mount once near the app root. Renders nothing most of the time; now and then
/// a traveler (tractor, bee, butterfly…) crosses the lower part of the screen,
/// then the next is scheduled. Touches pass straight through.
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
    if (s == null) return const SizedBox.shrink();
    return IgnorePointer(
      child: Transform.translate(
        offset: Offset(0, MediaQuery.sizeOf(context).height * s.$2),
        child: KeyedSubtree(key: ValueKey(_id), child: s.$1.build(onDone: _done)),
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
