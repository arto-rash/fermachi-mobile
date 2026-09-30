// Delights ported from components/Delights.tsx (group B): Snail, Dragonfly,
// CarrotPull, Beehive, AppleWorm, Corn, Grapes.
//
// The drawings follow the RN originals; the motion goes further, using the
// classic principles: anticipation, squash & stretch, follow-through and
// overlapping action, arcs, secondary motion and eased timing.
//
// Each delight runs off one master `once()` clock and computes every part as a
// pure function of the elapsed ms. That makes lag easy (evaluate the same
// function a few ms earlier), velocity easy (finite difference), and keeps the
// screenshot test deterministic.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'kit.dart';
import 'pool.dart';

final List<DelightEntry> kGroupB = [
  DelightEntry('Snail', ({onDone}) => Snail(onDone: onDone), shotsAt: const [1100, 2050, 2330, 2690, 3500]),
  DelightEntry('Dragonfly', ({onDone}) => Dragonfly(onDone: onDone), shotsAt: const [600, 900, 1500, 1700, 2600, 2950]),
  DelightEntry('CarrotPull', ({onDone}) => CarrotPull(onDone: onDone), shotsAt: const [300, 520, 640, 700, 740, 760, 790, 840, 960, 1600, 2200]),
  DelightEntry('Beehive', ({onDone}) => Beehive(onDone: onDone), shotsAt: const [200, 330, 700, 1500, 2400, 2800]),
  DelightEntry(
    'AppleWorm',
    ({onDone}) => AppleWorm(onDone: onDone),
    shotsAt: const [330, 560, 620, 700, 780, 840, 900, 1560, 2100, 2620, 2700, 2760],
  ),
  DelightEntry('Corn', ({onDone}) => Corn(onDone: onDone), shotsAt: const [180, 450, 900, 1330, 1450, 2150, 2780]),
  DelightEntry('Grapes', ({onDone}) => Grapes(onDone: onDone), shotsAt: const [250, 500, 1000, 2140, 2350, 2600]),
];

const _lin = Curves.linear;
const _inOutQuad = Curves.easeInOutQuad;

/// Keyframes with a curve per segment: `(ms, value, curve into this key)`.
double _kf(double t, List<(double, double, Curve)> keys) {
  if (t <= keys.first.$1) return keys.first.$2;
  for (var i = 0; i < keys.length - 1; i++) {
    final (t0, v0, _) = keys[i];
    final (t1, v1, c) = keys[i + 1];
    if (t <= t1) {
      final u = t1 == t0 ? 1.0 : (t - t0) / (t1 - t0);
      return v0 + (v1 - v0) * c.transform(u.clamp(0.0, 1.0));
    }
  }
  return keys.last.$2;
}

/// Velocity (units per ms) of a pure function of time, by finite difference.
double _vel(double Function(double) f, double ms, [double h = 16]) => (f(ms) - f(ms - h)) / h;

/// A damped oscillation kicked at ms 0: zero before, rings and dies after.
double _ring(double ms, {double period = 900, double decay = 600}) => ms <= 0 ? 0 : math.exp(-ms / decay) * math.sin(ms / period * 2 * math.pi);

/// A spring settle 0 → 1 starting at [t0], lasting [dur] ms.
double _spring(double ms, double t0, double dur, {double bounce = 0.35, double cycles = 2.2}) =>
    SpringOut(bounce: bounce, cycles: cycles).transform(((ms - t0) / dur).clamp(0.0, 1.0));

/// 0 before [t0], eased 0 → 1 up to [t1].
double _ramp(double ms, double t0, double t1, [Curve c = _inOutQuad]) => c.transform(((ms - t0) / (t1 - t0)).clamp(0.0, 1.0));

/// A downward triangle (RN zero-size View with a thick top border).
class _Tri extends StatelessWidget {
  const _Tri({required this.left, required this.top, required this.w, required this.h, required this.color});
  final double left, top, w, h;
  final Color color;
  @override
  Widget build(BuildContext context) => Positioned(
    left: left,
    top: top,
    child: CustomPaint(size: Size(w, h), painter: _TriPainter(color)),
  );
}

class _TriPainter extends CustomPainter {
  _TriPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TriPainter old) => old.color != color;
}

// ---- Snail: inches in, stops to look around, inches off ----------------------
const _snailFoot = Color(0xFFD6A866);
const _snailFootDk = Color(0xFFBD8E4D);
const _snailShell = Color(0xFFCAA15A);
const _snailShellDk = Color(0xFFA9803F);
const _slime = Color(0xB396C8D2);
const _slimeGlint = Color(0xFFE4F5F8);

class Snail extends StatefulWidget {
  const Snail({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Snail> createState() => _SnailState();
}

class _SnailState extends State<Snail> with TickerProviderStateMixin, DelightScene {
  static const _total = 4400;
  static const _stride = 30.0; // px travelled per inch (stretch + catch up)
  static const _start = -120.0;
  late final clock = once(_total, onDone: () => finish(widget.onDone));

  /// Left edge of the snail over time: ease in, stop mid-screen, ease out.
  double _x(double ms, double sw) {
    final stop = sw * 0.46 - 39;
    return _kf(ms, [(0, _start, _lin), (1900, stop, Curves.easeOutSine), (2720, stop, _lin), (4400, sw + 120, Curves.easeInSine)]);
  }

  @override
  Widget build(BuildContext context) {
    final sw = screenW(context), sh = screenH(context);
    final y = sh * 0.6;
    return animate((_) {
      final ms = clock.raw * _total;
      final x = _x(ms, sw);
      // The gait is tied to distance, so it slows and stops with the snail.
      final ph = (x - _start) / _stride;
      final s = 0.5 - 0.5 * math.cos(ph * 2 * math.pi); // 0 gathered .. 1 stretched
      final sLag = 0.5 - 0.5 * math.cos((ph - 0.2) * 2 * math.pi); // stalks trail the head
      // Pause: stalks extend, look back at the trail, blink, look ahead.
      final ext = _kf(ms, [(1880, 0, _lin), (2080, 1, const BackOut(2.2)), (2560, 1, _lin), (2720, 0, _inOutQuad)]);
      final look = _kf(ms, [
        (2060, 0, _lin),
        (2200, -1, _inOutQuad),
        (2360, -1, _lin),
        (2500, 0.7, _inOutQuad),
        (2600, 0.7, _lin),
        (2720, 0, _inOutQuad),
      ]);
      final blink = _kf(ms, [(2280, 1, _lin), (2320, 0.1, _lin), (2380, 1, _lin)]);
      // Stopping: the shell's momentum tips it forward and it rocks back.
      final shellDeg = 6 * _ring(ms - 1780, period: 520, decay: 260);
      // Anticipation before setting off again: lean back, then go.
      final lean = _kf(ms, [(2580, 0, _lin), (2700, -1, Curves.easeOut), (2860, 0, _inOutQuad)]);
      final front = 7 * s + 3 * lean;

      final tail = x + 4;
      return DelightLayer(
        children: [
          // slime trail: fades with distance behind the snail
          for (var k = 0; k < 8; k++)
            if (tail - (k + 1) * 28 > _start - 30)
              Box(left: tail - (k + 1) * 28 - 1, top: y + 50, w: 30, h: 3, r: 2, color: _slime, opacity: 0.5 * (1 - k / 8)),
          // glints on the fresh slime that sparkle as the snail passes
          for (var gx = 18.0; gx < sw; gx += 54)
            if (tail - gx > 0 && tail - gx < 260) _glint(gx, y + 51.5, tail - gx),
          Box(
            left: 0,
            top: 0,
            w: 78,
            h: 56,
            dx: x,
            dy: y - s * 1.2,
            children: [
              GroundShadow(left: 0, top: 46, w: 72, altitude: 0, opacity: 0.8),
              // foot: stretches forward from the tail, thins as it stretches
              Box(
                left: 2,
                bottom: 2,
                w: 64,
                h: 16,
                origin: Alignment.bottomLeft,
                scaleX: 1 + 0.11 * s,
                scaleY: 1 - 0.08 * s,
                children: const [
                  Box(
                    left: 0,
                    bottom: 0,
                    w: 64,
                    h: 14,
                    color: _snailFoot,
                    bw: 2.5,
                    radius: BorderRadius.only(
                      topLeft: Radius.circular(6),
                      bottomLeft: Radius.circular(9),
                      topRight: Radius.circular(14),
                      bottomRight: Radius.circular(9),
                    ),
                  ),
                  Box(left: 4, bottom: 0, w: 56, h: 4, color: _snailFootDk, opacity: 0.5, r: 2),
                ],
              ),
              // head + eye-stalks ride the front of the foot
              Box(
                left: 0,
                top: 0,
                w: 78,
                h: 56,
                dx: front,
                children: [
                  const Box(
                    left: 48,
                    bottom: 8,
                    w: 22,
                    h: 22,
                    color: _snailFoot,
                    bw: 2.5,
                    radius: BorderRadius.only(
                      topLeft: Radius.circular(10),
                      topRight: Radius.circular(14),
                      bottomRight: Radius.circular(12),
                      bottomLeft: Radius.circular(4),
                    ),
                  ),
                  _stalk(left: 58, len: 16 + 7 * ext, eye: 7, deg: -2 + 7 * sLag + look * 16 - lean * 6, blink: blink, look: look, pupil: true),
                  _stalk(left: 50, len: 13 + 6 * ext, eye: 6, deg: -12 + 7 * sLag + look * 14 - lean * 8, blink: blink, look: look, pupil: false),
                ],
              ),
              // spiral shell: lags the head, rocks on the stop
              Box(
                left: 4,
                bottom: 8,
                w: 40,
                h: 40,
                r: 20,
                color: _snailShell,
                bw: 3,
                center: true,
                dx: 2 * s + 1.5 * lean,
                dy: -1.5 * s,
                origin: Alignment.bottomCenter,
                deg: shellDeg - 2 * lean + (s - 0.5) * 3,
                children: const [
                  Box(w: 28, h: 28, r: 14, bw: 2.5, bc: _snailShellDk),
                  Box(w: 16, h: 16, r: 8, bw: 2.5),
                  Box(w: 5, h: 5, r: 3, color: _snailShellDk),
                ],
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _stalk({
    required double left,
    required double len,
    required double eye,
    required double deg,
    required double blink,
    required double look,
    required bool pupil,
  }) => Box(
    left: left,
    bottom: 26,
    w: 4,
    h: len + 2,
    origin: Alignment.bottomCenter,
    deg: deg,
    children: [
      Box(bottom: 0, left: 1, w: 2.5, h: len, color: _snailFoot, bw: 1),
      Box(
        top: 0,
        left: -1,
        w: eye,
        h: eye,
        r: eye / 2,
        color: Pal.paper,
        bw: 1.5,
        scaleY: blink,
        children: [if (pupil) Box(top: 1.5, left: 2 + look * 0.8, w: 2.5, h: 2.5, r: 2, color: Pal.ink)],
      ),
    ],
  );

  /// [d] = px the tail is past this glint: a quick sparkle, then a soft sheen.
  Widget _glint(double gx, double gy, double d) {
    final spark = seq(d, [(0, 0), (16, 1), (70, 0)]);
    final sheen = seq(d, [(0, 0), (16, 1), (260, 0)]);
    return Box(
      left: gx - 6,
      top: gy - 6,
      w: 12,
      h: 12,
      center: true,
      opacity: sheen,
      children: [
        Box(w: 12 * spark, h: 1.5, r: 1, color: _slime),
        Box(w: 1.5, h: 12 * spark, r: 1, color: _slime),
        const Box(w: 4, h: 4, r: 2, color: _slimeGlint, bw: 1, bc: _slime),
      ],
    );
  }
}

// ---- Dragonfly: darts, stops dead to hover, darts again ----------------------
const _dfly = Color(0xFF2F9E8F);
const _dflyDk = Color(0xFF1F7E72);
const _dwing = Color(0xB8C4E8EC); // rgba(196,232,236,0.72)

class Dragonfly extends StatefulWidget {
  const Dragonfly({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Dragonfly> createState() => _DragonflyState();
}

class _DragonflyState extends State<Dragonfly> with TickerProviderStateMixin, DelightScene {
  static const _total = 3200;
  late final flap = loop(70, curve: _inOutQuad, reverse: true); // fast wings
  late final clock = once(_total, onDone: () => finish(widget.onDone));

  /// Flight path (top-left of the body box). Darts use back curves: a small
  /// pull back before launching (anticipation) and an overshoot on the stop.
  Offset _pos(double ms, double sw, double sh) {
    final ax = sw * 0.24, ay = sh * 0.36;
    final bx = sw * 0.58, by = sh * 0.29;
    final x = _kf(ms, [
      (0, -110, _lin),
      (850, ax, const BackOut(1.3)),
      (1450, ax, _lin),
      (1950, bx, Curves.easeInOutBack),
      (2500, bx, _lin),
      (3200, sw + 110, Curves.easeInBack),
    ]);
    var y = _kf(ms, [
      (0, sh * 0.3, _lin),
      (850, ay, Curves.easeOutCubic),
      (1450, ay, _lin),
      (1950, by, Curves.easeInOutCubic),
      (2500, by, _lin),
      (3200, sh * 0.2, Curves.easeInCubic),
    ]);
    // arcs: dip in on the first dart, hop over on the second
    y += 28 * math.sin(math.pi * _ramp(ms, 0, 850, _lin));
    y -= 38 * math.sin(math.pi * _ramp(ms, 1450, 1950, _inOutQuad));
    // hovering is never still
    return Offset(x + 3 * math.sin(ms / 170), y + 4 * math.sin(ms / 115 + 1));
  }

  Widget _wing(double deg, int phase, double sweep) {
    final f = phase == 1 ? flap.value : 1 - flap.value;
    // wings fold back at speed and trail open again when it stops
    final d = deg * (1 - 0.4 * sweep) + deg.sign * f * 7;
    return Box(
      left: 12,
      top: 22,
      w: 48,
      h: 9,
      origin: Alignment.centerRight,
      deg: d,
      opacity: 0.45 + 0.45 * f,
      children: const [
        Box(left: 0, top: 0, w: 48, h: 9, r: 5, color: _dwing, bw: 1.5, bc: Color(0x732B2A26)),
        Box(top: 4, left: 5, w: 38, h: 1, color: Color(0x4D2B2A26)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final sw = screenW(context), sh = screenH(context);
    final ground = sh * 0.58;
    return animate((_) {
      final ms = clock.raw * _total;
      final p = _pos(ms, sw, sh);
      Offset v(double m) => (_pos(m, sw, sh) - _pos(m - 16, sw, sh)) / 16;
      final vel = v(ms);
      final speedN = (vel.distance / 0.9).clamp(0.0, 1.0);
      final sweep = (v(ms - 90).distance / 0.9).clamp(0.0, 1.0);
      // bank into the heading when fast, level (with a small pitch bob) when hovering
      final heading = math.atan2(vel.dy, vel.dx.abs() + 0.15) * 180 / math.pi;
      final deg = heading.clamp(-32.0, 32.0) * speedN + 3 * math.sin(ms / 115) * (1 - speedN);
      final (sx, sy) = squash(speedN, amount: 0.12);
      final altitude = ((ground - p.dy - 27) / (sh * 0.45)).clamp(0.0, 1.0);
      return DelightLayer(
        children: [
          GroundShadow(left: 0, top: ground, w: 72, altitude: altitude, dx: p.dx + 14),
          Box(
            left: 0,
            top: 0,
            w: 92,
            h: 54,
            dx: p.dx,
            dy: p.dy,
            deg: deg,
            scaleX: sx,
            scaleY: sy,
            children: [
              // speed lines behind the tail
              for (var i = 0; i < 3; i++)
                Box(left: -4 - 30 * speedN - i * 4, top: 19 + i * 7, w: 26 * speedN, h: 1.5, r: 1, color: const Color(0x592B2A26), opacity: speedN),
              // wings: two long, narrow pairs, shimmering as they beat
              _wing(-30, 0, sweep),
              _wing(-54, 1, sweep),
              _wing(30, 1, sweep),
              _wing(54, 0, sweep),
              // long abdomen
              const Box(left: 2, top: 22, w: 56, h: 9, color: _dfly, bw: 2, r: 5),
              const Box(left: 12, top: 24, w: 2, h: 5, color: _dflyDk),
              const Box(left: 22, top: 24, w: 2, h: 5, color: _dflyDk),
              const Box(left: 32, top: 24, w: 2, h: 5, color: _dflyDk),
              // thorax
              const Box(left: 54, top: 18, w: 18, h: 17, r: 8, color: _dflyDk, bw: 2),
              // head + big eyes
              const Box(left: 70, top: 17, w: 16, h: 18, r: 8, color: _dfly, bw: 2),
              const Box(left: 78, top: 16, w: 9, h: 9, r: 5, color: Color(0xFF1B1B1B), bw: 1.5),
              const Box(left: 78, top: 25, w: 9, h: 9, r: 5, color: Color(0xFF1B1B1B), bw: 1.5),
            ],
          ),
        ],
      );
    });
  }
}

// ---- Carrot harvest: it resists, then pops out of the soil -------------------
const _carrot = Color(0xFFE8772E);
const _carrotDk = Color(0xFFC8591A);
const _carrotLeaf = Color(0xFF4FAF5B);
const _soil = Color(0xFF7A4A28);
const _soilDk = Color(0xFF5F3A20);

class CarrotPull extends StatefulWidget {
  const CarrotPull({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<CarrotPull> createState() => _CarrotPullState();
}

class _CarrotPullState extends State<CarrotPull> with TickerProviderStateMixin, DelightScene {
  static const _total = 3180;
  static const _pop = 760.0; // the moment it comes free
  late final clock = once(_total, onDone: () => finish(widget.onDone));

  static const _leaves = [
    (deg: -38.0, h: 30.0, c: _carrotLeaf),
    (deg: -20.0, h: 40.0, c: Color(0xFF63BE67)),
    (deg: -3.0, h: 46.0, c: _carrotLeaf),
    (deg: 14.0, h: 41.0, c: Color(0xFF63BE67)),
    (deg: 32.0, h: 32.0, c: _carrotLeaf),
  ];

  /// Carrot offset: one tug where it barely budges, then the second tug keeps
  /// going and becomes one clean pull out of the soil (no dip, no hop).
  static double _y(double ms) {
    if (ms < _pop) {
      return _kf(ms, [
        (0, 54, _lin),
        (420, 54, _lin),
        (520, 48, Curves.easeOut),
        (620, 54, _inOutQuad),
        (680, 54, _lin),
        (_pop, 50, Curves.easeInQuad), // the second tug builds speed into the pull
      ]);
    }
    return 50 + (-42 - 50) * _spring(ms, _pop, 900, bounce: 0.25, cycles: 1.6);
  }

  /// How hard the (invisible) hand is pulling: peaks on each tug.
  static double _tug(double ms) => _kf(ms, [
    (420, 0, _lin),
    (520, 1, Curves.easeOut),
    (620, 0.2, _inOutQuad),
    (680, 0.3, _lin),
    (_pop, 1.4, Curves.easeIn),
    (_pop + 60, 0, Curves.easeOut),
  ]);

  @override
  Widget build(BuildContext context) => animate((_) {
    final ms = clock.raw * _total;
    final y = _y(ms);
    final vy = _vel(_y, ms); // px/ms, negative = rising
    final tug = _tug(ms);
    // stretch along the motion while it flies, round again at rest
    final st = (vy.abs() * 0.2).clamp(0.0, 0.24);
    // spin on the pop, then a happy wiggle once it settles
    final spin =
        9 * _ring(ms - _pop, period: 520, decay: 380) + 6 * math.sin((ms - 1650) / 95) * seq(ms, [(1650, 0), (1800, 1), (2300, 1), (2500, 0)]);
    // the mound bulges on each tug and heaves when the carrot tears free
    final heave = seq(ms, [(_pop - 20, 0), (_pop + 60, 1), (_pop + 320, 0)], curve: Curves.easeOut);
    final (msx, msy) = squash(0.45 * tug - 0.9 * heave, amount: 0.12);
    final exit = _ramp(ms, 2700, 3180);
    final hole = _ramp(ms, _pop, _pop + 120);
    final tC = (ms - _pop) / 1000;
    return DelightLayer(
      alignment: Alignment.center,
      children: [
        Box(
          w: 160,
          h: 190,
          opacity: 1 - exit,
          scale: 1 - 0.08 * exit,
          children: [
            // the carrot, clipped at the middle of the mound so the buried part never shows
            Box(
              left: 0,
              top: -120,
              w: 160,
              h: 259,
              clip: true,
              children: [
                Box(
                  left: 48,
                  top: 146,
                  w: 64,
                  h: 100,
                  dy: y,
                  deg: spin,
                  scaleX: 1 / (1 + st),
                  scaleY: 1 + st,
                  children: [
                    // leafy crown: stretched by the tugs, flung open by the pop, each leaf a beat later
                    for (final (i, f) in _leaves.indexed) _leaf(f, i, ms, tug),
                    // body: a plain, slightly wide downward triangle
                    const _Tri(left: 7, top: 30, w: 50, h: 80, color: Pal.ink),
                    const _Tri(left: 12, top: 33, w: 40, h: 70, color: _carrot),
                    for (final (i, ty) in const [46.0, 62.0, 78.0].indexed)
                      Box(top: ty, left: (64 - (28 - i * 7)) / 2, w: 28 - i * 7.0, h: 2, color: _carrotDk, r: 1),
                  ],
                ),
              ],
            ),
            // soil mound, in front, hides the buried carrot
            Box(
              left: 14,
              bottom: 28,
              w: 132,
              h: 40,
              origin: Alignment.bottomCenter,
              scaleX: msx,
              scaleY: msy,
              children: [
                const Box(left: 0, bottom: 6, w: 132, h: 34, color: _soil, bw: 2.5, r: 16),
                const Box(left: 0, bottom: 0, w: 132, h: 12, color: _soilDk, opacity: 0.5, r: 6),
                // the hole it left behind
                Box(left: 44, top: 3, w: 44, h: 9, r: 5, color: const Color(0xFF3A2414), bw: 2, opacity: hole, scaleX: 0.4 + 0.6 * hole),
              ],
            ),
            // crumbs kicked up by the tugs, a burst on the pop (with gravity);
            // they vanish at the soil line instead of falling through it
            Box(
              left: -60,
              top: -80,
              w: 280,
              h: 222,
              clip: true,
              children: [
                Particles(
                  t: (ms - 510) / 1000,
                  x: 140,
                  y: 204,
                  style: const ParticleStyle(color: _soilDk, size: 4, grow: 0, border: Pal.ink),
                  count: 3,
                  every: 0.01,
                  life: 0.5,
                  vx: const (-70, 70),
                  vy: const (-130, -70),
                  gravity: 700,
                  seed: 4,
                  until: 0.03,
                ),
                Particles(
                  t: tC,
                  x: 140,
                  y: 204,
                  style: const ParticleStyle(color: _soilDk, size: 6, grow: 0, border: Pal.ink),
                  count: 16,
                  every: 0.006,
                  life: 1.0,
                  vx: const (-130, 130),
                  vy: const (-320, -140),
                  gravity: 950,
                  seed: 11,
                  until: 0.1,
                ),
                Particles(
                  t: tC,
                  x: 140,
                  y: 202,
                  style: const ParticleStyle(color: Color(0x40A07850), size: 14, grow: 1.4),
                  count: 5,
                  every: 0.02,
                  life: 0.7,
                  vx: const (-60, 60),
                  vy: const (-50, -15),
                  seed: 5,
                  until: 0.1,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  });

  Widget _leaf(({double deg, double h, Color c}) f, int i, double ms, double tug) {
    // follow-through: the leaves react to the body's motion a moment later,
    // outer leaves later still, so the crown ripples
    final lagMs = ms - 40 - (i - 2).abs() * 22;
    final up = -_vel(_y, lagMs);
    final spread = (up * 1.3).clamp(-0.45, 1.0);
    final wig = 5 * math.sin((lagMs - 1650) / 95) * seq(lagMs, [(1650, 0), (1800, 1), (2300, 1), (2500, 0)]);
    final shiver = 2.5 * math.sin(ms / 45 + i) * seq(ms, [(120, 0), (250, 1), (420, 0.5), (_pop, 1), (_pop + 40, 0)]);
    return Box(
      top: 0,
      left: 28,
      w: 8,
      h: f.h,
      color: f.c,
      bw: 1.5,
      radius: const BorderRadius.only(
        topLeft: Radius.circular(5),
        topRight: Radius.circular(5),
        bottomLeft: Radius.circular(2),
        bottomRight: Radius.circular(2),
      ),
      origin: Alignment.bottomCenter,
      deg: f.deg * (1 + spread) + (f.deg.sign == 0 ? 1 : f.deg.sign) * 8 * spread - wig + shiver,
      scaleY: 1 + 0.14 * tug - 0.12 * spread.clamp(0.0, 1.0),
      scaleX: 1 - 0.1 * tug,
    );
  }
}

// ---- Beehive: lands with a thud, bees pour out, loop it, and fly home --------
const _hive = Color(0xFFF1EAD6);
const _hiveDk = Color(0xFFD8CDB0);
const _hiveWood = Color(0xFF9A7B4F);

class Beehive extends StatefulWidget {
  const Beehive({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Beehive> createState() => _BeehiveState();
}

class _BeehiveState extends State<Beehive> with TickerProviderStateMixin, DelightScene {
  static const _total = 3360;
  static const _land = 300.0;
  static const _bees = 5;
  static const _door = Offset(90, 150); // entrance slot, container coords
  static const _floor = 175.0; // the ground under the legs
  late final flap = loop(90, curve: _inOutQuad, reverse: true);
  late final clock = once(_total, onDone: () => finish(widget.onDone));

  static double _launch(int i) => 360 + i * 120.0;
  static double _home(int i) => 2380 + i * 70.0;

  /// Angle along the figure-8, with its own speed and a little speed wobble.
  static double _angle(int i, double ms) {
    final dir = i.isOdd ? 1 : -1;
    final period = 2300 + i * 170.0;
    return i * 1.3 + dir * (ms / period * 2 * math.pi + 0.3 * math.sin(ms / 380 + i * 1.7));
  }

  static Offset _orbit(int i, double ms) {
    final a = _angle(i, ms);
    final rx = 74.0 + (i % 2) * 12, ry = 30.0 + (i % 3) * 7;
    // Gerono lemniscate: loops left and right of the hive, crossing at its middle
    return Offset(90 + rx * math.sin(a), 84 + i * 5 + ry * 2 * math.sin(a) * math.cos(a));
  }

  static Offset _beePos(int i, double ms) {
    final out = Curves.easeOutCubic.transform(((ms - _launch(i)) / 520).clamp(0.0, 1.0));
    final back = Curves.easeInCubic.transform(((ms - _home(i)) / 380).clamp(0.0, 1.0));
    final o = _orbit(i, ms);
    final p = Offset.lerp(_door, o, out)!;
    return Offset.lerp(p, _door, back)!;
  }

  /// Squash (+) / stretch (-) of the hive: stretched in the fall, a thud and a jiggle after.
  static double _impact(double ms) => ms < _land ? -0.5 * (ms / _land) * (ms / _land) : math.exp(-(ms - _land) / 130) * math.cos((ms - _land) / 55);

  Widget _bee(int i, double ms) {
    final p = _beePos(i, ms);
    final v = (_beePos(i, ms) - _beePos(i, ms - 16)) / 16;
    // turning around squeezes the bee flat for a frame, which reads as a turn
    final face = (v.dx / 0.04).clamp(-1.0, 1.0);
    final faceX = face.abs() < 0.2 ? 0.2 * (face.isNegative ? -1 : 1) : face;
    final back = ((ms - _home(i)) / 380).clamp(0.0, 1.0);
    final out = ((ms - _launch(i)) / 520).clamp(0.0, 1.0);
    final f = flap.value;
    return Box(
      left: p.dx - 7,
      top: p.dy - 5,
      w: 14,
      h: 10,
      scaleX: faceX,
      deg: (v.dy * 60).clamp(-22.0, 22.0) * faceX.sign,
      scale: (0.5 + 0.5 * out) * (1 - 0.5 * back),
      children: [
        Box(
          left: 2,
          top: -3,
          w: 7,
          h: 5,
          r: 3,
          color: Pal.wing,
          bw: 1,
          origin: Alignment.bottomCenter,
          opacity: 0.6 + f * 0.4,
          scaleX: 0.4 + f * 0.6,
        ),
        const Box(left: 0, top: 2, w: 12, h: 8, r: 4, color: Pal.yellow, bw: 1.5),
        const Box(left: 3, top: 2, w: 2, h: 8, color: Pal.ink),
        const Box(left: 7, top: 2, w: 2, h: 8, color: Pal.ink),
        const Box(left: 11, top: 4, w: 4, h: 4, r: 2, color: Pal.ink),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => animate((_) {
    final ms = clock.raw * _total;
    final fall = _kf(ms, [(0, -90, _lin), (_land, 0, Curves.easeInQuad)]);
    final (sx, sy) = squash(_impact(ms), amount: 0.16);
    // lid and roof settle a beat after the boxes (overlapping action)
    final lidLag = 3 * _impact(ms - 50).clamp(-1.0, 1.0);
    final exit = _ramp(ms, 2950, 3360);
    final alive = [for (var i = 0; i < _bees; i++) ms > _launch(i) && ms < _home(i) + 380];
    // a bee crossing right passes in front of the hive, crossing left passes behind
    bool front(int i) {
      if (ms < _launch(i) + 400 || ms > _home(i) + 120) return true;
      final dir = i.isOdd ? 1 : -1;
      return math.cos(_angle(i, ms)) * dir > 0;
    }

    return DelightLayer(
      alignment: Alignment.center,
      children: [
        Box(
          w: 180,
          h: 175,
          opacity: math.min(1, ms / 150) * (1 - exit),
          scale: 1 - 0.06 * exit,
          children: [
            GroundShadow(left: 38, top: _floor - 11, w: 104, altitude: (-fall / 90).clamp(0.0, 1.0), opacity: 0.75),
            for (var i = 0; i < _bees; i++)
              if (alive[i])
                GroundShadow(
                  left: _beePos(i, ms).dx - 8,
                  top: _floor - 3,
                  w: 16,
                  altitude: ((_floor - _beePos(i, ms).dy) / 140).clamp(0.0, 1.0),
                  opacity: 0.8,
                ),
            // a little pollen drifting out from behind the hive
            Particles(
              t: (ms - 520) / 1000,
              x: 90,
              y: 148,
              style: const ParticleStyle(color: Pal.gold, size: 3.5, grow: 0.2),
              count: 9,
              every: 0.26,
              life: 1.3,
              vx: const (-60, 60),
              vy: const (-34, -10),
              gravity: 6,
              seed: 3,
              until: 2.2,
            ),
            for (var i = 0; i < _bees; i++)
              if (alive[i] && !front(i)) _bee(i, ms),
            Box(
              left: 0,
              top: 0,
              w: 180,
              h: 175,
              dy: fall,
              origin: Alignment.bottomCenter,
              scaleX: sx,
              scaleY: sy,
              children: [
                // legs + landing board
                const Box(bottom: 0, left: 56, w: 6, h: 12, color: _hiveWood, bw: 2),
                const Box(bottom: 0, left: 118, w: 6, h: 12, color: _hiveWood, bw: 2),
                const Box(bottom: 10, left: 44, w: 92, h: 10, color: _hiveWood, bw: 2.5, r: 3),
                // bottom box (brood chamber) with frame lines
                Box(
                  bottom: 19,
                  left: 52,
                  w: 76,
                  h: 36,
                  color: _hive,
                  bw: 3,
                  r: 4,
                  children: [
                    for (final lx in const [16.0, 30.0, 44.0, 58.0]) Box(left: lx, top: 5, w: 2, h: 26, color: _hiveDk),
                  ],
                ),
                // entrance slot
                const Box(bottom: 21, left: 74, w: 32, h: 7, color: Color(0xFF3A2A1A), bw: 2, r: 2),
                // top box (super) with frame lines
                Box(
                  bottom: 55,
                  left: 57,
                  w: 66,
                  h: 30,
                  color: _hive,
                  bw: 3,
                  r: 4,
                  children: [
                    for (final lx in const [14.0, 27.0, 40.0, 53.0]) Box(left: lx, top: 5, w: 2, h: 20, color: _hiveDk),
                  ],
                ),
                // telescoping lid + gable roof
                Box(bottom: 83, left: 50, w: 80, h: 12, color: _hiveWood, bw: 3, r: 3, dy: lidLag),
                Box(
                  bottom: 93,
                  left: 62,
                  w: 56,
                  h: 14,
                  color: _hiveWood,
                  bw: 3,
                  radius: const BorderRadius.vertical(top: Radius.circular(9)),
                  dy: lidLag * 1.6,
                ),
              ],
            ),
            for (var i = 0; i < _bees; i++)
              if (alive[i] && front(i)) _bee(i, ms),
          ],
        ),
      ],
    );
  });
}

// ---- Apple with a cheeky caterpillar poking out, smiling --------------------
const _apple = Color(0xFFD83C34);
const _appleStem = Color(0xFF6B4A2A);
const _appleLeaf = Color(0xFF4FAF5B);
const _cat = Color(0xFF7AC74F);
const _catDk = Color(0xFF5FA838);
const _hole = Color(0xFF3A1512);
const _holeRim = Color(0xFF6E1C18);

/// Everything above the hole's middle line, plus the hole disc itself: the
/// worm shows above the apple and inside the hole, never on the apple skin
/// below the hole's middle.
class _HoleClip extends CustomClipper<Path> {
  const _HoleClip(this.c, this.r);
  final Offset c;
  final double r;
  @override
  Path getClip(Size size) => Path()
    ..addRect(Rect.fromLTRB(0, 0, size.width, c.dy))
    ..addOval(Rect.fromCircle(center: c, radius: r));
  @override
  bool shouldReclip(_HoleClip old) => old.c != c || old.r != r;
}

class AppleWorm extends StatefulWidget {
  const AppleWorm({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<AppleWorm> createState() => _AppleWormState();
}

class _AppleWormState extends State<AppleWorm> with TickerProviderStateMixin, DelightScene {
  static const _total = 3360;
  static const _land = 320.0;
  static const _pop = 800.0;
  static const _duck = 2480.0;
  late final clock = once(_total, onDone: () => finish(widget.onDone));

  /// Worm depth in the hole: peeks, ducks (anticipation), springs out, and at
  /// the end rises a touch before diving home.
  static double _wy(double ms) {
    if (ms < _pop) {
      return _kf(ms, [(0, 64, _lin), (460, 64, _lin), (600, 38, Curves.easeOut), (680, 38, _lin), (_pop, 50, _inOutQuad)]);
    }
    if (ms < _duck) return 50 * (1 - _spring(ms, _pop, 700, bounce: 0.3, cycles: 1.8));
    return _kf(ms, [(_duck, 0, _lin), (2580, -6, Curves.easeOut), (2780, 64, Curves.easeInQuad)]);
  }

  /// Head turn: look left, blink, look right, back to the viewer.
  static double _look(double ms) =>
      _kf(ms, [(1300, 0, _lin), (1480, -1, _inOutQuad), (1700, -1, _lin), (1900, 0.9, _inOutQuad), (2150, 0.9, _lin), (2330, 0, _inOutQuad)]);

  @override
  Widget build(BuildContext context) => animate((_) {
    final ms = clock.raw * _total;
    final drop = _kf(ms, [(0, -120, _lin), (_land, 0, Curves.easeInQuad)]);
    final impact = ms < _land ? -0.6 * ms / _land : math.exp(-(ms - _land) / 120) * math.cos((ms - _land) / 55);
    final (asx, asy) = squash(impact, amount: 0.14);
    // idle sway, plus a kick when the worm springs out
    final sway = 3 * math.sin((ms - _land) / 640) * _ramp(ms, _land, _land + 600) + 4 * _ring(ms - _pop - 40, period: 560, decay: 380);
    final wy = _wy(ms);
    final wv = _vel(_wy, ms);
    final st = (wv.abs() * 0.35).clamp(0.0, 0.3);
    final look = _look(ms);
    final lookLag = _look(ms - 90) - look; // antennae trail the head
    final droop = (-_vel(_wy, ms - 60) * 30).clamp(-12.0, 28.0); // and flop on the pop
    final hDeg = look * 16 - sway * 0.6 + 3 * math.sin(ms / 260) * _ramp(ms, 1100, 1300) * (1 - _ramp(ms, 2300, 2450));
    final blink = _kf(ms, [(1600, 1, _lin), (1640, 0.1, _lin), (1700, 1, _lin), (2230, 1, _lin), (2270, 0.1, _lin), (2330, 1, _lin)]);
    final exit = _ramp(ms, 2900, 3360);
    return DelightLayer(
      alignment: Alignment.center,
      children: [
        Box(
          w: 160,
          h: 150,
          center: true,
          opacity: math.min(1, ms / 160) * (1 - exit),
          scale: 1 - 0.1 * exit,
          children: [
            GroundShadow(left: 22, top: 106, w: 88, altitude: (-drop / 120).clamp(0.0, 1.0), opacity: 0.75),
            Box(
              w: 150,
              h: 88,
              dy: drop,
              origin: const Alignment(0, 0.9),
              deg: sway,
              scaleX: asx,
              scaleY: asy,
              children: [
                // stem + leaf, nestled in the top dimple; the leaf flutters after the landing
                const Box(top: 2, left: 56, w: 5, h: 20, color: _appleStem, bw: 1.5, r: 2, deg: -12),
                Box(
                  top: 2,
                  left: 60,
                  w: 24,
                  h: 15,
                  color: _appleLeaf,
                  bw: 2,
                  radius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                    topRight: Radius.circular(3),
                    bottomLeft: Radius.circular(3),
                  ),
                  origin: Alignment.bottomLeft,
                  deg: 12 + 14 * _ring(ms - _land - 30, period: 420, decay: 320) - sway * 1.5,
                ),
                // apple body: two lobes give it a dimple at the top, not a perfect circle
                const Box(top: 22, left: 16, w: 54, h: 62, r: 27, color: _apple, bw: 3),
                const Box(top: 22, left: 48, w: 54, h: 62, r: 27, color: _apple, bw: 3),
                const Box(top: 31, left: 33, w: 52, h: 46, r: 22, color: _apple),
                const Box(top: 34, left: 27, w: 15, h: 11, r: 6, color: Color(0x73FFFFFF)),
                // the hole: a dark interior the worm comes out of
                const Box(top: 42, left: 66, w: 32, h: 32, r: 16, color: _hole, bw: 3.5, bc: _holeRim),
                // the caterpillar, masked to the hole: above the hole's middle it
                // is free, below it only what is inside the hole shows
                Positioned(
                  left: 52,
                  top: -68,
                  child: ClipPath(
                    clipper: const _HoleClip(Offset(30, 126), 13.5),
                    child: SizedBox(
                      width: 100,
                      height: 140,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Box(
                            left: 11,
                            top: 74,
                            w: 56,
                            h: 70,
                            dx: 3 * (1 - wy / 50).clamp(0.0, 1.0), // centred in the hole, leans a touch once out
                            dy: wy,
                            origin: const Alignment(0, 0.6),
                            scaleX: 1 / (1 + st),
                            scaleY: 1 + st,
                            children: [
                              // body segments curving upward, each trailing the head a little more
                              const Box(left: 8, top: 46, w: 15, h: 15, r: 8, color: _catDk, bw: 2),
                              Box(left: 13, top: 34, w: 16, h: 16, r: 8, color: _cat, bw: 2, dx: -lookLag * 2 + look * 0.8),
                              Box(left: 16, top: 22, w: 16, h: 16, r: 8, color: _catDk, bw: 2, dx: -lookLag * 3 + look * 1.8),
                              _head(hDeg, look, lookLag, droop, blink),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // the front lip of the hole, over the worm, hides where it goes in
                Box(
                  top: 58,
                  left: 65,
                  w: 34,
                  h: 17,
                  clip: true,
                  children: const [Box(top: -17, left: 0, w: 34, h: 34, r: 17, bw: 3.5, bc: _holeRim)],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  });

  Widget _antenna(double left, double base, double deg) => Box(
    left: left,
    top: -11,
    w: 5,
    h: 12,
    origin: Alignment.bottomCenter,
    deg: base + deg,
    children: const [
      Box(left: 1.5, top: 3, w: 2, h: 9, color: Pal.ink, r: 1),
      Box(left: 0, top: 0, w: 5, h: 5, r: 3, color: Pal.ink),
    ],
  );

  Widget _head(double hDeg, double look, double lookLag, double droop, double blink) => Box(
    left: 9 + look * 2.5,
    top: 2,
    w: 26,
    h: 26,
    origin: Alignment.bottomCenter,
    deg: hDeg,
    children: [
      const Box(left: 0, top: 0, w: 26, h: 26, r: 13, color: _cat, bw: 2.5),
      _antenna(4, -20 - droop, lookLag * 26),
      _antenna(17, 20 + droop, lookLag * 26),
      // eyes glance where the head turns, and blink
      Box(top: 7, left: 6 + look * 1.5, w: 5, h: 5, r: 3, color: Pal.ink, scaleY: blink),
      Box(top: 7, left: 15 + look * 1.5, w: 5, h: 5, r: 3, color: Pal.ink, scaleY: blink),
      // the smile
      Positioned(
        top: 14,
        left: 7 + look * 1.2,
        child: Container(
          width: 12,
          height: 7,
          decoration: const BoxDecoration(
            border: Border(
              left: BorderSide(color: Pal.ink, width: 2.5),
              right: BorderSide(color: Pal.ink, width: 2.5),
              bottom: BorderSide(color: Pal.ink, width: 2.5),
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(8)),
          ),
        ),
      ),
    ],
  );
}

// ---- Corn: springs up, husk unfurls, pops a few kernels -----------------------
const _corn = Color(0xFFF4C430);
const _cornDk = Color(0xFFD49B1E);
const _husk = Color(0xFF5FA838);
const _huskDk = Color(0xFF4A8C2E);
const _silk = Color(0xFFCAA15A);

class Corn extends StatefulWidget {
  const Corn({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Corn> createState() => _CornState();
}

class _CornState extends State<Corn> with TickerProviderStateMixin, DelightScene {
  static const _total = 3160;
  late final clock = once(_total, onDone: () => finish(widget.onDone));

  // popcorn: (time ms, start x, start y, vx px/s, vy px/s)
  static const _pops = [(1330.0, 62.0, 66.0, -80.0, -300.0), (1680.0, 80.0, 56.0, 90.0, -330.0), (2030.0, 66.0, 92.0, -50.0, -270.0)];

  static double _sway(double ms) => math.sin(ms / 600) * _ramp(ms, 400, 1200) + 1.2 * _ring(ms - 150, period: 800, decay: 500);

  /// Squash (+) / stretch (-) from the pops: swell before each, jolt after.
  static double _popKick(double ms) {
    var v = 0.0;
    for (final p in _pops) {
      final d = ms - p.$1;
      if (d > -90 && d <= 0) v += 0.5 * (1 + d / 90);
      if (d > 0) v -= 0.7 * math.exp(-d / 80) * math.cos(d / 50);
    }
    return v;
  }

  Widget _popcorn(double ms, (double, double, double, double, double) p) {
    final t = (ms - p.$1) / 1000;
    if (t < 0 || t > 1.1) return const SizedBox.shrink();
    final x = p.$2 + p.$4 * t, y = p.$3 + p.$5 * t + 0.5 * 950 * t * t;
    final grow = _spring(ms, p.$1, 260, bounce: 0.5, cycles: 1.2);
    return Box(
      left: x - 7,
      top: y - 6,
      w: 14,
      h: 12,
      scale: (0.3 + 0.7 * grow) * 1.25,
      deg: p.$4 * t * 2.4,
      opacity: seq(t, [(0.75, 1), (1.1, 0)]),
      children: const [
        Box(left: 0, top: 3, w: 8, h: 8, r: 4, color: Pal.paper, bw: 1.5),
        Box(left: 5, top: 0, w: 8, h: 8, r: 4, color: Pal.paper, bw: 1.5),
        Box(left: 6, top: 5, w: 7, h: 7, r: 4, color: Color(0xFFFFF1C2), bw: 1.5),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => animate((_) {
    final ms = clock.raw * _total;
    // grows up out of the ground with a springy overshoot
    final g = _spring(ms, 0, 760, bounce: 0.3, cycles: 1.5);
    final gx = (1 - 0.3 * (g - 1)).clamp(0.82, 1.18);
    // leaves home: stretch up (anticipation), then sink back into the soil
    final out = _kf(ms, [(2700, 0, _lin), (3160, 1, Curves.easeInBack)]);
    final (kx, ky) = squash(_popKick(ms), amount: 0.1);
    final s = _sway(ms);
    final sDeg = s * 4;
    // husk leaves unfurl one after another, then trail the sway
    double husk(int k) => _spring(ms, 120 + k * 90, 650, bounce: 0.35, cycles: 1.7);
    final huskLag = (_sway(ms - 130) - s) * 7;
    final silkLag = (_sway(ms - 220) - s) * 16;
    return DelightLayer(
      alignment: Alignment.center,
      children: [
        Box(
          w: 140,
          h: 180,
          opacity: math.min(1, ms / 120) * (1 - _ramp(ms, 2980, 3160)),
          children: [
            GroundShadow(left: 26, top: 162, w: 88, altitude: 0),
            Box(
              bottom: 10,
              left: 50,
              w: 40,
              h: 160,
              origin: Alignment.bottomCenter,
              deg: sDeg,
              scaleX: gx * kx,
              scaleY: g * ky * (1 - out),
              children: [
                // husk leaves
                Box(bottom: 0, left: -10, w: 22, h: 72, color: _husk, bw: 2, r: 10, origin: Alignment.bottomRight, deg: -18 * husk(0) + huskLag),
                Box(bottom: 0, right: -10, w: 22, h: 72, color: _husk, bw: 2, r: 10, origin: Alignment.bottomLeft, deg: 18 * husk(1) + huskLag * 1.2),
                Box(bottom: 0, left: 10, w: 20, h: 62, color: _huskDk, bw: 2, r: 9, origin: Alignment.bottomCenter, scaleY: 0.6 + 0.4 * husk(2)),
                // the cob with a kernel grid
                Box(
                  bottom: 38,
                  left: 3,
                  w: 34,
                  h: 98,
                  color: _corn,
                  bw: 2.5,
                  r: 17,
                  clip: true,
                  children: [
                    for (var c = 0; c < 3; c++) Box(left: 8 + c * 9.0, top: 0, w: 1.5, h: 98, color: _cornDk, opacity: 0.55),
                    for (var r = 0; r < 7; r++) Box(top: 8 + r * 13.0, left: 0, w: 34, h: 1.5, color: _cornDk, opacity: 0.55),
                  ],
                ),
                // silk tuft: the loosest part, trails the most
                for (final (k, x) in const [-8.0, 0.0, 8.0].indexed)
                  Box(
                    bottom: 130,
                    left: 18 + x,
                    w: 2,
                    h: 14,
                    color: _silk,
                    r: 1,
                    origin: Alignment.bottomCenter,
                    deg: x * 2 + silkLag * (1 + k * 0.2) + 6 * _ring(ms - 260 - k * 40, period: 380, decay: 260),
                  ),
              ],
            ),
            // soil tuft at the base, in front of the stalk
            const Box(
              left: 40,
              top: 160,
              w: 60,
              h: 14,
              color: _soil,
              bw: 2,
              radius: BorderRadius.vertical(top: Radius.circular(10), bottom: Radius.circular(4)),
            ),
            for (final p in _pops) _popcorn(ms, p),
          ],
        ),
      ],
    );
  });
}

// ---- Grapes: the bunch drops on its stem, swings, and loses a grape ----------
const _grape = Color(0xFF8160A8);
const _grapeDk = Color(0xFF664A87);
const _grapeLeaf = Color(0xFF5FA838);
const _grapeRows = [4, 3, 2, 1];

class Grapes extends StatefulWidget {
  const Grapes({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Grapes> createState() => _GrapesState();
}

class _GrapesState extends State<Grapes> with TickerProviderStateMixin, DelightScene {
  static const _total = 3260;
  static const _drop = 2170.0; // the bottom grape lets go
  static const _pivot = Offset(75, 40); // where the bunch hangs from the stem
  late final clock = once(_total, onDone: () => finish(widget.onDone));

  /// Swing of the bunch: kicked by the arrival and by the grape letting go,
  /// with a gentle breeze in between.
  static double _swing(double ms) =>
      0.35 * math.sin(ms / 620) * _ramp(ms, 300, 1100) +
      1.1 * _ring(ms - 420, period: 1100, decay: 750) -
      0.9 * _ring(ms - _drop, period: 900, decay: 600);

  /// Centre of grape (r, c): each row springs down and swings a beat after the
  /// row above it, so the bunch moves like something soft.
  static Offset _grapeAt(int r, int c, double ms) {
    final count = _grapeRows[r];
    final cx = 39 + (72 - 15.0 * count) / 2 + c * 15 - 2 + 9.5;
    final cy = 40 + r * 12.0 + 9.5;
    final g = _spring(ms, 120 + r * 50, 820, bounce: 0.1, cycles: 1.4);
    final bounce = -4 * _ring(ms - _drop - r * 30, period: 420, decay: 260);
    final rel = Offset(cx - _pivot.dx, (cy - _pivot.dy) * (0.3 + 0.7 * g) + bounce);
    final th = rad(_swing(ms - r * 85) * 7);
    return _pivot + Offset(rel.dx * math.cos(th) - rel.dy * math.sin(th), rel.dx * math.sin(th) + rel.dy * math.cos(th));
  }

  /// Grapes plump up row by row as the bunch drops in.
  static double _plump(int r, double ms) => 0.55 + 0.45 * _ramp(ms, 60 + r * 50, 420 + r * 50, Curves.easeOutBack);

  Widget _grapeBox(Offset c, Color color, {double sx = 1, double sy = 1, double scale = 1, double opacity = 1}) => Box(
    left: c.dx - 9.5,
    top: c.dy - 9.5,
    w: 19,
    h: 19,
    r: 10,
    color: color,
    bw: 2,
    scaleX: sx,
    scaleY: sy,
    scale: scale,
    origin: Alignment.topCenter,
    opacity: opacity,
    children: const [Box(left: 4, top: 3.5, w: 4, h: 4, r: 2, color: Color(0x59FFFFFF))],
  );

  @override
  Widget build(BuildContext context) => animate((_) {
    final ms = clock.raw * _total;
    final exit = _ramp(ms, 2800, 3260);
    final sw = _swing(ms);
    // the loose grape: sags and stretches (anticipation), then falls with gravity
    final sag = _kf(ms, [(1960, 0, _lin), (_drop, 1, Curves.easeIn)]);
    final ft = (ms - _drop) / 1000;
    final falling = ft > 0;
    final loose = falling ? _grapeAt(3, 0, _drop) + Offset(18 * ft, 2 + 0.5 * 1700 * ft * ft) : _grapeAt(3, 0, ms) + Offset(0, 2 * sag);
    return DelightLayer(
      alignment: Alignment.center,
      children: [
        Box(
          w: 150,
          h: 180,
          opacity: math.min(1, ms / 140) * (1 - exit),
          scale: 1 - 0.06 * exit,
          children: [
            // stem, then a leaf attached at its top that flutters after the bunch
            const Box(top: 20, left: 70, w: 5, h: 22, color: Color(0xFF6B4A2A), bw: 1.5, r: 2),
            Box(
              top: 8,
              left: 73,
              w: 28,
              h: 16,
              color: _grapeLeaf,
              bw: 2,
              radius: const BorderRadius.only(
                topLeft: Radius.circular(9),
                topRight: Radius.circular(9),
                bottomRight: Radius.circular(9),
                bottomLeft: Radius.circular(3),
              ),
              origin: Alignment.bottomLeft,
              deg: 28 + (_swing(ms - 160) - sw) * 10 + sw * 3,
            ),
            Box(
              top: 16,
              left: 74,
              w: 12,
              h: 1.5,
              color: Pal.ink,
              opacity: 0.4,
              origin: Alignment.centerLeft,
              deg: 28 + (_swing(ms - 160) - sw) * 10 + sw * 3,
            ),
            // the bunch; lower rows paint over the ones above, like the RN flex layout
            for (var r = 0; r < _grapeRows.length - 1; r++)
              for (var c = 0; c < _grapeRows[r]; c++) _grapeBox(_grapeAt(r, c, ms), (r + c).isOdd ? _grape : _grapeDk, scale: _plump(r, ms)),
            _grapeBox(
              loose,
              _grape,
              sx: falling ? 0.9 : 1 - 0.08 * sag,
              sy: falling ? 1.14 : 1 + 0.16 * sag,
              scale: _plump(3, ms),
              opacity: falling ? seq(ft, [(0.25, 1), (0.6, 0)]) : 1,
            ),
          ],
        ),
      ],
    );
  });
}
