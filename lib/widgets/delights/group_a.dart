// Delights ported from components/Delights.tsx (group A): Butterfly,
// WateringCan, Drone, Windmill, RainCloud, Ladybug.
//
// Past the RN originals, each one is driven by a single master timeline
// (`T` = elapsed ms) and keyframed with the classic principles: anticipation
// before big moves, squash & stretch on impacts, follow-through on the parts
// that trail, arcs and banking, and a ground shadow under anything airborne.
// Everything is a pure function of `T`, so the screenshot test is stable.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'kit.dart';
import 'pool.dart';

final List<DelightEntry> kGroupA = [
  DelightEntry('Butterfly', ({onDone}) => Butterfly(onDone: onDone), shotsAt: const [700, 1150, 1500, 2000]),
  DelightEntry('WateringCan', ({onDone}) => WateringCan(onDone: onDone), shotsAt: const [300, 780, 1000, 1800, 2700, 2960]),
  DelightEntry('Drone', ({onDone}) => Drone(onDone: onDone), shotsAt: const [800, 1150, 1700, 2250, 2700]),
  DelightEntry('Windmill', ({onDone}) => Windmill(onDone: onDone), shotsAt: const [160, 330, 1500, 2950]),
  DelightEntry('RainCloud', ({onDone}) => RainCloud(onDone: onDone), shotsAt: const [500, 860, 1000, 1900, 2800, 3150]),
  DelightEntry('Ladybug', ({onDone}) => Ladybug(onDone: onDone), shotsAt: const [900, 1620, 1820, 2050, 2400, 3000]),
];

// ---------------------------------------------------------------- local motion helpers

/// 0 before [a], 1 after [b], linear between.
double _win(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);

/// Damped sine for follow-through wobbles: 0 at u=0, swings, dies out by u=1.
double _ring(double u, {double cycles = 1.5, double decay = 4}) =>
    (u <= 0 || u >= 1) ? 0 : math.exp(-decay * u) * math.sin(u * math.pi * 2 * cycles);

/// Kit SpringOut (0 → overshoot → 1) on a clamped input.
double _spring(double u, {double bounce = 0.35, double cycles = 1.4}) =>
    SpringOut(bounce: bounce, cycles: cycles).transform(u.clamp(0.0, 1.0));

/// Stable pseudo-random 0..1 for particle [k] (no state, so frames never drift).
double _rnd(int k, int salt) {
  final v = math.sin(k * 12.9898 + salt * 78.233) * 43758.5453;
  return v - v.floorToDouble();
}

/// Rotate [p] about [c] by [deg] (clockwise on screen, like Box.deg).
Offset _rot(Offset p, Offset c, double deg) {
  final a = rad(deg), d = p - c;
  return Offset(c.dx + d.dx * math.cos(a) - d.dy * math.sin(a), c.dy + d.dx * math.sin(a) + d.dy * math.cos(a));
}

// ---- Water drops shared by the can and the cloud ----------------------------
const _water = Color(0xFF7FD0F0);
const _waterDk = Color(0xFF2C7FA3);

/// One drop thrown from [o] with velocity [v] (px/s) under gravity [g]; it
/// flies stretched along its velocity, then hits y = [ground] and leaves an
/// expanding splash ring plus two tiny hops. [age] is seconds since release.
Iterable<Widget> _drop(double age, {required Offset o, required Offset v, required double ground, double g = 950, double w = 6, bool hops = true, double splash = 20}) sync* {
  if (age < 0) return;
  final disc = v.dy * v.dy + 2 * g * (ground - o.dy);
  final land = disc <= 0 ? 0.0 : (-v.dy + math.sqrt(disc)) / g;
  if (age < land) {
    final x = o.dx + v.dx * age, y = o.dy + v.dy * age + 0.5 * g * age * age;
    final vy = v.dy + g * age;
    final speed = math.sqrt(v.dx * v.dx + vy * vy);
    final h = w * (1 + math.min(1.1, speed / 420));
    yield Box(
      left: x - w / 2,
      top: y - h / 2,
      w: w,
      h: h,
      r: w / 2,
      color: _water,
      bw: 1.2,
      bc: _waterDk,
      deg: math.atan2(vy, v.dx) * 180 / math.pi - 90,
      opacity: math.min(1, age / 0.04),
    );
    return;
  }
  final s = age - land;
  final lx = o.dx + v.dx * land;
  const ringLife = 0.36;
  if (s < ringLife) {
    final u = s / ringLife;
    final rw = 4 + splash * Curves.easeOutCubic.transform(u);
    yield Box(left: lx - rw / 2, top: ground - rw * 0.17, w: rw, h: rw * 0.34, r: rw, bw: 1.6, bc: _waterDk, opacity: (1 - u) * 0.9);
  }
  if (!hops) return;
  const hopLife = 0.26;
  if (s < hopLife) {
    for (final side in const [-1.0, 1.0]) {
      final hx = lx + side * 46 * s;
      final hy = ground - 110 * s + 0.5 * 900 * s * s;
      yield Box(left: hx - 1.75, top: hy - 1.75, w: 3.5, h: 3.5, r: 2, color: _water, bw: 1, bc: _waterDk, opacity: 1 - s / hopLife);
    }
  }
}

// ---- Butterfly (flap-and-glide flight on a wavy arc, banking into turns) ----
const _bWing = Color(0xFFE8732B);
const _bWing2 = Color(0xFFF2B134);
const _pollen = Color(0xFFF4C430);

class Butterfly extends StatefulWidget {
  const Butterfly({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Butterfly> createState() => _ButterflyState();
}

class _ButterflyState extends State<Butterfly> with TickerProviderStateMixin, DelightScene {
  static const _ms = 3000;
  late final m = once(_ms, onDone: () => finish(widget.onDone));

  /// Top-left of the 56x48 butterfly at time [t] (ms): a slow swooping arc
  /// with a faster flutter riding on it.
  Offset _pos(double t, double sw, double sh) {
    final p = Curves.easeInOutSine.transform((t / _ms).clamp(0.0, 1.0));
    return Offset(-80 + (sw + 160) * p, sh * 0.44 + math.sin(p * math.pi * 3.2) * 56 + math.sin(p * math.pi * 11) * 9);
  }

  static Widget _foreL(double sx) => Box(left: 0, top: 5, w: 24, h: 18, origin: Alignment.centerRight, scaleX: sx, color: _bWing, bw: 2, radius: const BorderRadius.only(topLeft: Radius.circular(14), bottomLeft: Radius.circular(10), topRight: Radius.circular(4), bottomRight: Radius.circular(4)));
  static Widget _hindL(double sx) => Box(left: 6, top: 25, w: 18, h: 14, origin: Alignment.centerRight, scaleX: sx, color: _bWing2, bw: 2, radius: const BorderRadius.only(bottomLeft: Radius.circular(12), topLeft: Radius.circular(4), topRight: Radius.circular(4), bottomRight: Radius.circular(4)));
  static Widget _foreR(double sx) => Box(left: 32, top: 5, w: 24, h: 18, origin: Alignment.centerLeft, scaleX: sx, color: _bWing, bw: 2, radius: const BorderRadius.only(topRight: Radius.circular(14), bottomRight: Radius.circular(10), topLeft: Radius.circular(4), bottomLeft: Radius.circular(4)));
  static Widget _hindR(double sx) => Box(left: 32, top: 25, w: 18, h: 14, origin: Alignment.centerLeft, scaleX: sx, color: _bWing2, bw: 2, radius: const BorderRadius.only(bottomRight: Radius.circular(12), topRight: Radius.circular(4), topLeft: Radius.circular(4), bottomLeft: Radius.circular(4)));

  @override
  Widget build(BuildContext context) {
    final sw = screenW(context), sh = screenH(context);
    return animate((_) {
      final t = m.raw * _ms;
      final pos = _pos(t, sw, sh);
      final v = _pos(t + 20, sw, sh) - _pos(t - 20, sw, sh);
      final heading = math.atan2(v.dy, v.dx) * 180 / math.pi;
      // Power strokes while climbing, lazy glides on the way down.
      final climb = -v.dy / (v.distance + 1e-3);
      final power = 0.3 + 0.7 * ((climb + 0.15) / 0.55).clamp(0.0, 1.0);
      final phi = t / 210 * math.pi * 2;
      final fore = (1 - math.cos(phi)) / 2; // 0 open .. 1 closed
      final hind = (1 - math.cos(phi - 0.8)) / 2; // hindwings trail the forewings
      final sxF = 1 - 0.6 * power * fore, sxH = 1 - 0.6 * power * hind;
      final lift = -fore * 3.5 * power; // each downstroke lifts the body
      final antenna = math.sin(phi - 1.6) * 6 * power;

      final groundY = sh * 0.44 + 118;
      final altitude = ((groundY - pos.dy - 48) / 135).clamp(0.0, 1.0);

      return DelightLayer(children: [
        GroundShadow(left: pos.dx + 4, top: groundY, w: 48, altitude: altitude),
        // pollen shaken loose, drifting down behind
        for (var k = 0; k < 16; k++) ..._pollenDot(t, k, sw, sh),
        Box(left: 0, top: 0, w: 56, h: 48, dx: pos.dx, dy: pos.dy + lift, deg: (heading * 0.45).clamp(-24.0, 24.0) + 6, children: [
          _hindL(sxH),
          _hindR(sxH),
          _foreL(sxF),
          _foreR(sxF),
          const Box(left: 25, top: 9, w: 6, h: 30, r: 3, color: Color(0xFF23221F), bw: 1.5),
          Box(top: 1, left: 25, w: 1.5, h: 9, color: Pal.ink, origin: Alignment.bottomCenter, deg: -22 + antenna),
          Box(top: 1, left: 30, w: 1.5, h: 9, color: Pal.ink, origin: Alignment.bottomCenter, deg: 22 + antenna),
        ]),
      ]);
    });
  }

  Iterable<Widget> _pollenDot(double t, int k, double sw, double sh) sync* {
    final te = 250 + k * 160.0;
    final age = (t - te) / 1000;
    const life = 0.9;
    if (age < 0 || age > life) return;
    final o = _pos(te, sw, sh) + const Offset(28, 34);
    final x = o.dx - 10 * age + (_rnd(k, 1) - 0.5) * 14 * age;
    final y = o.dy + 16 * age + 14 * age * age;
    final s = 5.5 * (1 - 0.4 * age / life) * (0.8 + 0.4 * _rnd(k, 2));
    yield Box(left: x - s / 2, top: y - s / 2, w: s, h: s, r: s, color: _pollen, bw: 1, bc: const Color(0x662B2A26), opacity: 1 - age / life);
  }
}

// ---- Watering can: swings in, leans back, tips and pours, the sprout drinks --
const _can = Color(0xFF3A945A);
const _canDk = Color(0xFF2F7D4B);
const _soil = Color(0xFF7A4A28);
const _soilDk = Color(0xFF5F3A20);
const _sprout = Color(0xFF3F9A57);

class WateringCan extends StatefulWidget {
  const WateringCan({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<WateringCan> createState() => _WateringCanState();
}

class _WateringCanState extends State<WateringCan> with TickerProviderStateMixin, DelightScene {
  static const _ms = 3400;
  late final m = once(_ms, onDone: () => finish(widget.onDone));

  // Scene 220x190. The can (104x110) pivots about its handle, where a hand
  // would hold it; the rose outlet is where the water leaves.
  static const double _canL = 23, _canT = 4, _pour = 44, _ground = 161, _stemX = 137, _landX = 126;
  static const _grip = Offset(50, 18);
  static const _outlet = Offset(100.7, 26.8);
  static const _gripAlign = Alignment(50 / 52 - 1, 18 / 55 - 1);

  /// Can pose (dx, dy, deg) at [t] ms.
  static (double, double, double) _pose(double t) {
    double deg;
    if (t < 600) {
      deg = seq(t, const [(0, -30), (380, 9), (600, -1)]); // swings in, overshoots
    } else if (t < 820) {
      deg = seq(t, const [(600, -1), (820, -12)]); // anticipation: leans back
    } else if (t < 1300) {
      deg = -12 + (_pour + 12) * _spring((t - 820) / 480, bounce: 0.3); // tips, overshoots, settles
    } else if (t < 2480) {
      deg = _pour + math.sin((t - 1300) / 1180 * math.pi * 3) * 3; // gentle pouring rock
    } else if (t < 2800) {
      deg = _pour - (_pour + 4) * _spring((t - 2480) / 320, bounce: 0.25, cycles: 1.2); // rights itself
    } else if (t < 2920) {
      deg = seq(t, const [(2800, -4), (2920, 3)]);
    } else {
      deg = seq(t, const [(2920, 3), (3400, -20)], curve: Curves.easeInCubic);
    }

    final dx = t < 520
        ? seq(t, const [(0, -90), (520, 0)], curve: Curves.easeOutCubic)
        : t < 2920
            ? 0.0
            : seq(t, const [(2920, 0), (3400, 60)], curve: Curves.easeInCubic);

    double dy;
    if (t < 700) {
      dy = seq(t, const [(0, -70), (480, 5), (700, 0)]); // arc in, dips past, settles
    } else if (t < 820) {
      dy = seq(t, const [(700, 0), (820, -7)]); // lifts as it leans back
    } else if (t < 1000) {
      dy = seq(t, const [(820, -7), (1000, 3)]);
    } else if (t < 2480) {
      dy = 3 + math.sin((t - 1000) / 1480 * math.pi * 4) * 1.5;
    } else if (t < 2800) {
      dy = seq(t, const [(2480, 3), (2800, 0)]);
    } else if (t < 2920) {
      dy = seq(t, const [(2800, 0), (2920, 6)]); // anticipation dip before the lift
    } else {
      dy = seq(t, const [(2920, 6), (3400, -110)], curve: Curves.easeInCubic);
    }
    return (dx, dy, deg);
  }

  /// Rose outlet in scene coords, and the spout direction (deg) at [t].
  static (Offset, double) _nozzle(double t) {
    final (dx, dy, deg) = _pose(t);
    final grip = const Offset(_canL, _canT) + _grip;
    return (_rot(const Offset(_canL, _canT) + _outlet, grip, deg) + Offset(dx, dy), -28 + deg);
  }

  // Drops leave every 44 ms while the can is tipped; two slow drips follow.
  static const _pours = 38;
  static const _drips = [2700.0, 2880.0];

  Iterable<Widget> _water(double t) sync* {
    for (var k = 0; k < _pours + _drips.length; k++) {
      final drip = k >= _pours;
      final te = drip ? _drips[k - _pours] : 880 + k * 44.0;
      if (t < te) continue;
      final (o, dir) = _nozzle(te);
      if (!drip && _pose(te).$3 < 22) continue;
      final speed = drip ? 6.0 : 60 + (_rnd(k, 3) - 0.5) * 24;
      final a = rad(dir + (_rnd(k, 5) - 0.5) * 8);
      yield* _drop(
        (t - te) / 1000,
        o: o,
        v: Offset(math.cos(a) * speed, drip ? 0 : math.sin(a) * speed),
        ground: _ground,
        w: drip ? 5 : 6,
        hops: k.isEven,
      );
    }
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final t = m.raw * _ms;
        final (dx, dy, deg) = _pose(t);
        final canO = _win(t, 0, 180) * (1 - _win(t, 3180, 3400));
        final sceneO = _win(t, 0, 260) * (1 - _win(t, 3150, 3400));
        final grow = Curves.easeOutCubic.transform(_win(t, 1250, 2500));
        final wet = Curves.easeOutQuad.transform(_win(t, 1250, 2400));
        // Once it has had its fill the sprout perks up: a springy stretch,
        // and the leaves fling open a beat later (overlapping action).
        final perk = _ring(_win(t, 2380, 3200), cycles: 1.6, decay: 3.2);
        final spread = _ring(_win(t, 2470, 3300), cycles: 1.3, decay: 3.2);
        final drinking = _win(t, 1250, 1600) * (1 - _win(t, 2450, 2900));
        final sway = math.sin(t / 150) * 0.35 * drinking + perk * 0.4;
        final alt = (0.5 - dy / 110).clamp(0.0, 1.0);

        return DelightLayer(alignment: Alignment.center, children: [
          Box(w: 220, h: 190, children: [
            Box(left: 0, top: 0, w: 220, h: 190, opacity: sceneO, children: [
              // soil mound
              const Box(bottom: 0, left: 44, w: 132, h: 30, color: _soil, bw: 2.5, radius: BorderRadius.vertical(top: Radius.circular(22))),
              const Box(bottom: 17, left: 62, w: 96, h: 7, color: _soilDk, r: 4, opacity: 0.55),
              // dark wet patch spreading where the water soaks in
              Box(left: _landX - (8 + 22 * wet), top: _ground + 3, w: 16 + 44 * wet, h: 6, r: 40, color: _soilDk, opacity: 0.7 * math.min(1, wet * 3)),
              // the can's shadow on the soil
              GroundShadow(left: _canL + 14, top: _ground + 2, w: 70, altitude: alt, dx: dx + deg * 0.35, opacity: canO),
              // the seedling that drinks the water in
              _seedling(grow, sway, left: _stemX - 28, bottom: 22, stretch: 1 + 0.16 * perk, spread: spread),
            ]),
            // the stream and its splashes
            ..._water(t),
            // the watering can, pivoting about its handle
            Box(
              left: _canL,
              top: _canT,
              w: 104,
              h: 110,
              origin: _gripAlign,
              dx: dx,
              dy: dy,
              deg: deg,
              opacity: canO,
              children: const [
                // handle arc (RN: borderBottomWidth 0, so clip the bottom edge off)
                Box(left: 28, top: 4, w: 44, h: 30, clip: true, children: [
                  Box(left: 0, top: 0, w: 44, h: 34, bw: 4, radius: BorderRadius.vertical(top: Radius.circular(22))),
                ]),
                // body
                Box(left: 12, top: 30, w: 60, h: 54, color: _can, bw: 3, r: 14, clip: true, children: [
                  Box(left: 11, top: 0, w: 7, h: 54, color: Color(0x33FFFFFF)),
                  Box(left: 0, bottom: 0, w: 60, h: 15, color: _canDk),
                ]),
                // top rim
                Box(left: 14, top: 24, w: 56, h: 14, color: _canDk, bw: 3, r: 7),
                // spout
                Box(left: 60, top: 44, w: 38, h: 12, color: _can, bw: 3, r: 6, origin: Alignment.centerLeft, deg: -28),
                // rose (sprinkler head)
                Box(left: 80, top: 24, w: 22, h: 16, color: _canDk, bw: 3, r: 6, deg: -28, children: [
                  Box(left: 4, top: 4, w: 3, h: 3, r: 2, color: Pal.ink),
                  Box(left: 10, top: 6, w: 3, h: 3, r: 2, color: Pal.ink),
                ]),
              ],
            ),
          ]),
        ]);
      });
}

// A little plant: stem grows, a lower pair then an upper pair of leaves unfurl,
// so the full-grown sprout reads as a complete plant (not two bare leaves).
// [stretch] scales it up from the base (volume kept), [spread] flings the
// leaves open (follow-through after a perk).
const double _seedStem = 46;

Widget _seedling(double grow, double sway, {required double left, required double bottom, double stretch = 1, double spread = 0}) {
  double s(double a, double b) => interp(grow, [a, b], const [0, 1], clamp: true);
  final lLow = s(0.26, 0.56), rLow = s(0.34, 0.64), lTop = s(0.54, 0.84), rTop = s(0.66, 0.96);
  final fl = spread * 16;
  return Box(
    bottom: bottom,
    left: left,
    w: 56,
    h: _seedStem + 28,
    origin: Alignment.bottomCenter,
    deg: sway * 5 * math.min(1, grow * 1.6),
    scaleY: stretch,
    scaleX: 1 / math.sqrt(stretch),
    children: [
      // stem (RN alignItems center)
      Box(bottom: 0, left: 25.5, w: 5, h: interp(grow, const [0, 1], const [2, _seedStem], clamp: true), color: _sprout, bw: 2, r: 3),
      // lower pair of leaves, a little smaller
      Box(bottom: 0, left: 0, w: 56, h: 18, dy: -interp(grow, const [0, 1], const [2, _seedStem * 0.46], clamp: true), children: [
        _seedLeaf(right: 27, origin: Alignment.bottomRight, s: lLow, deg: -52 - fl * 0.6, flip: true, small: true),
        _seedLeaf(left: 27, origin: Alignment.bottomLeft, s: rLow, deg: 52 + fl * 0.6, small: true),
      ]),
      // upper pair at the tip, the main V
      Box(bottom: 0, left: 0, w: 56, h: 20, dy: -interp(grow, const [0, 1], const [2, _seedStem], clamp: true), children: [
        _seedLeaf(right: 27, origin: Alignment.bottomRight, s: lTop, deg: -36 - fl, flip: true),
        _seedLeaf(left: 27, origin: Alignment.bottomLeft, s: rTop, deg: 36 + fl),
      ]),
    ],
  );
}

Widget _seedLeaf({double? left, double? right, required Alignment origin, required double s, required double deg, bool flip = false, bool small = false}) {
  final w = small ? 19.0 : 25.0;
  final h = small ? 13.0 : 16.0;
  final r = Radius.circular(h - 2);
  const k = Radius.circular(5);
  return Box(
    bottom: 0,
    left: left,
    right: right,
    w: w,
    h: h,
    origin: origin,
    opacity: s,
    scale: s,
    deg: deg,
    children: [
      Box(
        left: 0,
        top: 0,
        w: w,
        h: h,
        color: Pal.leaf,
        bw: 2,
        radius: BorderRadius.only(topLeft: flip ? k : r, topRight: flip ? r : k, bottomLeft: flip ? k : r, bottomRight: flip ? r : k),
      ),
      Box(left: 3.5, top: h / 2 - 0.75, w: w - 7, h: 1.5, color: Pal.ink, opacity: 0.5),
    ],
  );
}

// ---- Crop-spraying drone: flies in, brakes, hovers and mists, dashes off ----
const _drone = Color(0xFF46566B);
const _droneDk = Color(0xFF2F3A4F);
const _mist = Color(0xFFB4E2CB);

class Drone extends StatefulWidget {
  const Drone({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Drone> createState() => _DroneState();
}

class _DroneState extends State<Drone> with TickerProviderStateMixin, DelightScene {
  static const _ms = 3400;
  late final rotor = loop(120); // blade spin
  late final m = once(_ms, onDone: () => finish(widget.onDone));

  /// Top-left x of the 150x100 drone at [t] ms: decelerates in, hovers,
  /// backs up a touch (anticipation), then accelerates away.
  static double _x(double t, double sw) {
    final cx = sw / 2 - 75;
    if (t < 1050) return seq(t, [(0, -160), (1050, cx)], curve: Curves.easeOutCubic);
    if (t < 2050) return cx + math.sin((t - 1050) / 1000 * math.pi) * 10;
    if (t < 2280) return seq(t, [(2050, cx), (2280, cx - 14)]);
    return seq(t, [(2280, cx - 14), (3400, sw + 170)], curve: Curves.easeInCubic);
  }

  static double _y(double t, double sh) {
    final enter = t < 1050 ? seq(t, const [(0, -34), (1050, 0)], curve: Curves.easeOutCubic) : 0.0;
    final climb = t > 2280 ? seq(t, const [(2280, 0), (3400, -46)], curve: Curves.easeInQuad) : 0.0;
    return sh * 0.34 + enter + climb + math.sin(t / 260) * 3.5;
  }

  /// Pitch: nose down while it rushes in, flares back to brake (with a springy
  /// settle), idles level, leans back before the dash, then pitches forward.
  static double _deg(double t) {
    if (t < 1000) return seq(t, const [(0, 14), (650, 7), (1000, -8)]);
    if (t < 1500) return -8 + 8 * _spring((t - 1000) / 500, bounce: 0.4, cycles: 1.6);
    if (t < 2050) return math.sin((t - 1500) / 550 * math.pi) * 2;
    if (t < 2280) return seq(t, const [(2050, 0), (2280, -9)]);
    return seq(t, const [(2280, -9), (2650, 17), (3400, 12)]);
  }

  Widget _rotor(double left, double top) => Box(left: left, top: top, w: 40, h: 40, center: true, children: [
        const Box(w: 40, h: 12, r: 6, color: Color(0x38788CA0), bw: 1, bc: Color(0x382B2A26)),
        Box(w: 40, h: 40, center: true, deg: rotor.value * 360, children: const [
          Box(w: 40, h: 4, r: 2, color: _droneDk, bw: 1),
          Box(w: 4, h: 40, r: 2, color: _droneDk, bw: 1),
        ]),
        const Box(w: 9, h: 9, r: 5, color: Pal.gold, bw: 1.5),
      ]);

  /// Mist left behind in world space: it inherits a little of the drone's
  /// speed, sinks and spreads out as it fades.
  Iterable<Widget> _mistPuff(double t, int k, double sw, double sh) sync* {
    final te = 600 + k * 68.0;
    final age = (t - te) / 1000;
    const life = 0.85;
    if (age < 0 || age > life) return;
    final deg = _deg(te);
    final origin = Offset(_x(te, sw), _y(te, sh));
    final nozzle = origin + _rot(Offset(k.isEven ? 62 : 88, 72), const Offset(75, 50), deg);
    final inherit = (_x(te + 10, sw) - _x(te - 10, sw)) / 20 * 1000 * 0.4;
    final vx = inherit + (_rnd(k, 7) - 0.5) * 26;
    final x = nozzle.dx + vx * age;
    final y = nozzle.dy + 34 * age + 0.5 * 110 * age * age;
    final u = age / life;
    final s = 4.5 + 7 * u * (0.8 + 0.4 * _rnd(k, 9));
    yield Box(left: x - s / 2, top: y - s / 2, w: s, h: s, r: s, color: _mist, bw: 1, bc: const Color(0x552C7F5A), opacity: (1 - u) * 0.9 * math.min(1, age / 0.06));
  }

  @override
  Widget build(BuildContext context) {
    final sw = screenW(context), sh = screenH(context);
    return animate((_) {
      final t = m.raw * _ms;
      final x = _x(t, sw), y = _y(t, sh), deg = _deg(t);
      // Liquid in the tank lags the body and stays level-ish (slosh).
      final slosh = -_deg(t - 140) * 0.9;
      final level = 4 + 5 * _win(t, 600, 2500);
      final groundY = sh * 0.34 + 205;
      final alt = ((groundY - y - 82) / 160).clamp(0.0, 1.0);
      return DelightLayer(children: [
        GroundShadow(left: x + 20, top: groundY, w: 110, altitude: alt),
        for (var k = 0; k < 28; k++) ..._mistPuff(t, k, sw, sh),
        Box(left: 0, top: 0, w: 150, h: 100, dx: x, dy: y, deg: deg, children: [
          // booms out to the rotors
          const Box(left: 26, top: 36, w: 44, h: 5, color: _droneDk, bw: 1.5, r: 3, origin: Alignment.centerRight, deg: -20),
          const Box(left: 80, top: 36, w: 44, h: 5, color: _droneDk, bw: 1.5, r: 3, origin: Alignment.centerLeft, deg: 20),
          // rotors (spinning blades + blur disc)
          _rotor(4, 10),
          _rotor(106, 10),
          // body pod
          const Box(left: 45, top: 30, w: 60, h: 26, color: _drone, bw: 3, r: 13, children: [
            Box(left: 8, top: 6, w: 13, h: 13, r: 7, color: Color(0xFFCFE8FF), bw: 2),
            Box(right: 8, top: 8, w: 14, h: 9, r: 4, color: Pal.gold, bw: 1.5),
          ]),
          // spray tank under the body, its liquid sloshing
          Box(left: 58, top: 52, w: 34, h: 14, color: const Color(0x407FD0F0), bw: 2, radius: const BorderRadius.vertical(bottom: Radius.circular(8)), clip: true, children: [
            Box(left: -10, top: level, w: 54, h: 20, color: const Color(0xB37FD0F0), deg: slosh),
          ]),
          // landing skids
          const Box(left: 52, top: 64, w: 3, h: 14, color: Pal.ink, origin: Alignment.topCenter, deg: 13),
          const Box(left: 95, top: 64, w: 3, h: 14, color: Pal.ink, origin: Alignment.topCenter, deg: -13),
          const Box(left: 44, top: 78, w: 64, h: 4, color: Pal.ink, r: 2),
          // nozzles
          const Box(left: 60, top: 64, w: 4, h: 6, color: Pal.ink),
          const Box(left: 86, top: 64, w: 4, h: 6, color: Pal.ink),
        ]),
      ]);
    });
  }
}

// ---- Farm windmill: springs up, a gust spins the fan up, settles, sinks ----
const _millWood = Color(0xFF9A7B4F);
const _millBlade = Color(0xFFEEE6D2);
const _millN = 16;

class Windmill extends StatefulWidget {
  const Windmill({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Windmill> createState() => _WindmillState();
}

class _WindmillState extends State<Windmill> with TickerProviderStateMixin, DelightScene {
  static const _ms = 3200;
  late final m = once(_ms, onDone: () => finish(widget.onDone));

  /// Fan angle (deg): rocks back first, the wind catches it and it spins up,
  /// runs, winds down, and swings back a little as it stops.
  static double _fan(double t) {
    if (t < 400) return seq(t, const [(0, 0), (400, -14)]);
    if (t < 1100) return seq(t, const [(400, -14), (1100, 150)], curve: Curves.easeInQuad);
    if (t < 2300) return 150 + (t - 1100) * 0.45;
    if (t < 2850) return seq(t, const [(2300, 690), (2850, 830)], curve: Curves.easeOutQuad);
    return 830 - 12 * _ring(_win(t, 2850, 3200), cycles: 1, decay: 3);
  }

  /// Wind gust strength 0..1 (the streaks, the sway, the grass).
  static double _gust(double t) => math.pow(math.sin(math.pi * _win(t, 900, 2100)), 2).toDouble();

  /// Rise from the ground with stretch, land with squash, settle (scaleY).
  static double _sy(double t) {
    if (t < 620) return seq(t, const [(0, 0.3), (240, 1.14), (400, 0.88), (620, 1)]);
    if (t < 2760) return 1;
    if (t < 2900) return seq(t, const [(2760, 1), (2900, 1.07)]); // anticipation: stretches up
    return seq(t, const [(2900, 1.07), (3200, 0.15)], curve: Curves.easeInCubic);
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final t = m.raw * _ms;
        final sy = _sy(t);
        final sx = sy < 1 ? 1 + (1 - sy) * 0.45 : 1 / math.sqrt(sy);
        final o = _win(t, 0, 160) * (1 - _win(t, 2980, 3200));
        final g = _gust(t), gLag = _gust(t - 220);
        final speed = (_fan(t + 16) - _fan(t - 16)) / 32; // deg/ms
        final sway = math.sin(t / 700 * math.pi) * 2 + gLag * 5;
        final vane = -gLag * 12 + math.sin(t / 110) * 3 * (0.3 + g);
        return DelightLayer(alignment: Alignment.center, children: [
          Box(w: 170, h: 232, children: [
            // ground shadow + wind streaks stay put while the mill springs
            GroundShadow(left: 40, bottom: -7, w: 90, altitude: 0.2, opacity: o),
            for (var i = 0; i < 3; i++) ..._streak(t, i),
            Box(left: 0, top: 0, w: 170, h: 232, origin: Alignment.bottomCenter, scaleX: sx, scaleY: sy, opacity: o, children: [
              // lattice tower
              Box(bottom: 0, left: 50, w: 70, h: 150, children: [
                const Box(bottom: 0, left: 4, w: 5, h: 150, color: _millWood, bw: 2, origin: Alignment.bottomCenter, deg: 7),
                const Box(bottom: 0, right: 4, w: 5, h: 150, color: _millWood, bw: 2, origin: Alignment.bottomCenter, deg: -7),
                for (final (i, b) in const [16.0, 58.0, 100.0].indexed)
                  Box(bottom: b, left: 9 + i * 4.0, w: 52 - i * 8.0, h: 3, color: Pal.ink, deg: i.isOdd ? 7 : -7),
              ]),
              // head: tail vane + spinning fan, leans into the gust
              Box(bottom: 130, left: 35, w: 100, h: 100, center: true, origin: Alignment.bottomCenter, deg: sway, children: [
                // tail boom + vane (the vane flutters and trails the gust)
                const Box(left: 50, top: 47, w: 34, h: 4, color: Pal.ink),
                Box(left: 78, top: 38, w: 26, h: 22, color: _millBlade, bw: 2, r: 4, origin: Alignment.centerLeft, deg: vane),
                // fan of blades; they feather back as it spins faster
                Box(w: 92, h: 92, center: true, deg: _fan(t), children: [
                  for (var i = 0; i < _millN; i++)
                    Box(left: 0, top: 0, w: 92, h: 92, deg: i * (360 / _millN), children: [
                      Box(left: 42.5, top: 2, w: 7, h: 33, color: _millBlade, bw: 1.5, r: 2, deg: 13 + speed.abs() * 14),
                    ]),
                  const Box(w: 15, h: 15, r: 8, color: Pal.gold, bw: 2.5),
                ]),
              ]),
              // grass tufts at the foot, bending with the wind (phase-offset)
              for (var i = 0; i < 5; i++)
                Box(
                  bottom: 0,
                  left: 36.0 + i * 22 + (i.isOdd ? 4 : 0),
                  w: 4,
                  h: 12.0 + (i * 5) % 9,
                  r: 2,
                  color: Pal.leaf,
                  bw: 1.2,
                  origin: Alignment.bottomCenter,
                  deg: math.sin(t / 380 + i * 1.1) * 7 + _gust(t - i * 60) * 22,
                ),
            ]),
          ]),
        ]);
      });

  /// A wind streak sweeping across during the gust.
  Iterable<Widget> _streak(double t, int i) sync* {
    final u = _win(t, 950 + i * 260, 1650 + i * 260);
    if (u <= 0 || u >= 1) return;
    final x = -70 + 300 * Curves.easeInOutSine.transform(u);
    final w = 30 + 26 * math.sin(u * math.pi);
    yield Box(left: x, top: 40.0 + i * 34, w: w, h: 3, r: 2, color: Pal.ink, opacity: 0.45 * math.sin(u * math.pi));
  }
}

// ---- Rain cloud: drifts in, swells and wrings out rain, the sprout perks ---
const _cloud = Color(0xFFEEF1F5);
const _cloudDk = Color(0xFFD4DAE2);
const _cloudRain = Color(0xFFDCE2EA);

class RainCloud extends StatefulWidget {
  const RainCloud({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<RainCloud> createState() => _RainCloudState();
}

class _RainCloudState extends State<RainCloud> with TickerProviderStateMixin, DelightScene {
  static const _ms = 3500;
  late final m = once(_ms, onDone: () => finish(widget.onDone));

  // Scene 200x210; the cloud Box sits at (38, 6), 124x70; the soil top is y=192.
  static const double _ground = 192;

  static (double, double) _cloudOffset(double t) {
    final dx = t < 760 ? seq(t, const [(0, -130), (560, 7), (760, 0)]) : 0.0;
    final drift = t < 760 ? 0.0 : math.sin((t - 760) / 1300 * math.pi) * 8;
    double dy;
    if (t < 560) {
      dy = seq(t, const [(0, -34), (560, 0)], curve: Curves.easeOutCubic);
    } else if (t < 3000) {
      dy = 0;
    } else if (t < 3120) {
      dy = seq(t, const [(3000, 0), (3120, 5)]); // anticipation dip
    } else {
      dy = seq(t, const [(3120, 5), (3500, -60)], curve: Curves.easeInCubic);
    }
    final exitX = t > 3120 ? seq(t, const [(3120, 0), (3500, 70)], curve: Curves.easeInCubic) : 0.0;
    return (dx + drift + exitX, dy);
  }

  /// Cloud scale: wobbles on arrival, swells (inhales), wrings out as the
  /// rain starts, springs back; returns (scaleX, scaleY).
  static (double, double) _cloudScale(double t) {
    final land = 0.08 * _ring(_win(t, 560, 1100), cycles: 1.2, decay: 3);
    double s;
    if (t < 700) {
      s = 1;
    } else if (t < 880) {
      s = seq(t, const [(700, 1), (880, 1.08)]);
    } else if (t < 980) {
      s = seq(t, const [(880, 1.08), (980, 0.95)]);
    } else {
      s = 0.95 + 0.05 * _spring((t - 980) / 500, bounce: 0.4);
    }
    final breath = math.sin(t / 420) * 0.015;
    return (s * (1 + land) + breath, s / (1 + land) - breath);
  }

  static const _drops = 40;

  Iterable<Widget> _rain(double t) sync* {
    for (var k = 0; k < _drops; k++) {
      final te = 950 + k * 45.0;
      if (t < te) continue;
      final (cdx, cdy) = _cloudOffset(te);
      final o = Offset(38 + 16 + _rnd(k, 11) * 92 + cdx, 6 + 64 + cdy);
      final onSoil = o.dx > 40 && o.dx < 160;
      final age = (t - te) / 1000;
      if (!onSoil && age > 0.45) continue;
      yield* _drop(age, o: o, v: Offset(10, 110 + _rnd(k, 13) * 30), g: 900, ground: onSoil ? _ground : 260, w: 5, hops: k % 3 == 0, splash: 16);
    }
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final t = m.raw * _ms;
        final (cdx, cdy) = _cloudOffset(t);
        final (csx, csy) = _cloudScale(t);
        final sceneO = _win(t, 0, 280) * (1 - _win(t, 3180, 3500));
        final raining = _win(t, 700, 980) * (1 - _win(t, 2700, 3000));
        final fill = Color.lerp(_cloud, _cloudRain, raining)!;
        final grow = Curves.easeOutCubic.transform(_win(t, 1350, 2700));
        final perk = _ring(_win(t, 2650, 3350), cycles: 1.6, decay: 3.2);
        final spread = _ring(_win(t, 2730, 3450), cycles: 1.3, decay: 3.2);
        final sway = math.sin(t / 170) * 0.3 * raining + perk * 0.4;
        Widget puff(int i, double left, double top, double w, double h, double r) =>
            Box(left: left, top: top, w: w, h: h, r: r, color: fill, bw: 3, dy: math.sin(t / 380 + i * 1.7) * 1.8);
        return DelightLayer(alignment: Alignment.center, children: [
          Box(w: 200, h: 210, opacity: sceneO, children: [
            // soil the rain lands on
            const Box(bottom: -4, left: 36, w: 128, h: 22, color: _soil, bw: 2.5, radius: BorderRadius.vertical(top: Radius.circular(18))),
            GroundShadow(left: 50, top: _ground + 1, w: 100, altitude: 0.85, dx: cdx),
            // seedling drinking the rain
            _seedling(grow, sway, left: 72, bottom: 14, stretch: 1 + 0.16 * perk, spread: spread),
            // rain with splashes on the soil
            ..._rain(t),
            // the cloud; puffs bob out of phase so it breathes
            Box(top: 6, left: 38, w: 124, h: 70, dx: cdx, dy: cdy, origin: Alignment.bottomCenter, scaleX: csx, scaleY: csy, children: [
              puff(0, 0, 26, 50, 44, 24),
              puff(1, 30, 4, 60, 58, 30),
              puff(2, 72, 22, 52, 46, 25),
              // flat-ish underbelly to hide the inner outlines (RN borderTopWidth 0: clip the top edge off)
              Box(left: 8, top: 44, w: 108, h: 26, clip: true, children: [
                Box(left: 0, top: -3, w: 108, h: 29, color: Color.lerp(_cloudDk, const Color(0xFFC3CBD6), raining), bw: 3, radius: const BorderRadius.vertical(bottom: Radius.circular(20))),
              ]),
            ]),
          ]),
        ]);
      });
}

// ---- Ladybug: scuttles in, crouches, pops its shell and hops, scuttles off --
const _lady = Color(0xFFD6473C);
const _ladyDk = Color(0xFFB8392F);

class Ladybug extends StatefulWidget {
  const Ladybug({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Ladybug> createState() => _LadybugState();
}

class _LadybugState extends State<Ladybug> with TickerProviderStateMixin, DelightScene {
  static const _ms = 3600;
  late final m = once(_ms, onDone: () => finish(widget.onDone));

  static double _x(double t, double sw) {
    final cx = sw / 2 - 23;
    if (t < 1250) return seq(t, [(0, -90), (1250, cx)], curve: Curves.easeOutCubic);
    if (t < 1720) return cx;
    if (t < 2350) return seq(t, [(1720, cx), (2350, cx + 34)]);
    if (t < 2600) return cx + 34;
    return seq(t, [(2600, cx + 34), (3600, sw + 90)], curve: Curves.easeInCubic);
  }

  /// Shell opening 0..1: springs open, holds while the wings buzz, snaps shut.
  static double _open(double t) {
    if (t < 1680) return 0;
    if (t < 2280) return _spring((t - 1680) / 320, bounce: 0.3, cycles: 1.2);
    return math.max(-0.06, 1 - _spring((t - 2280) / 360, bounce: 0.35, cycles: 1.3));
  }

  @override
  Widget build(BuildContext context) {
    final sw = screenW(context), sh = screenH(context);
    return animate((_) {
      final t = m.raw * _ms;
      final x = _x(t, sw);
      // Legs step with distance travelled, so they stop when the bug stops.
      final step = x * 0.3;
      final leg = math.sin(step) * 15;
      final moving = ((_x(t + 10, sw) - _x(t - 10, sw)).abs() / 3).clamp(0.0, 1.0);
      // Top-down hop: higher = bigger, and the shadow slides away.
      final hop = t > 1720 && t < 2350 ? 4 * _win(t, 1720, 2350) * (1 - _win(t, 1720, 2350)) : 0.0;
      final crouch = seq(t, const [(1440, 1), (1680, 0.9), (1780, 1)]); // anticipation
      final landing = 1 - 0.1 * (t >= 2350 ? math.exp(-6 * _win(t, 2350, 2750)) * math.cos(_win(t, 2350, 2750) * math.pi * 3) : 0);
      final scale = crouch * landing * (1 + 0.3 * hop);
      final o = _open(t);
      final f = 0.55 + 0.45 * math.sin(t / 26);
      // Antennae trail the stops and the landing, and bounce with each step.
      final antenna = 18 * _ring(_win(t, 1150, 1750), cycles: 1.5, decay: 3.5) + 14 * _ring(_win(t, 2350, 2900), cycles: 1.5) + math.sin(step * 2) * 5 * moving;
      final heading = 90 + math.sin(step * 0.5) * 4 * moving + 5 * _ring(_win(t, 1150, 1700), cycles: 1, decay: 3);
      final baseY = sh * 0.55;
      const wingBc = Color(0x662B2A26);
      final landT = (t - 2350) / 1000;
      return DelightLayer(children: [
        // soft top-down shadow, drifting off as the bug rises
        Box(left: 0, top: 0, w: 42, h: 52, r: 22, color: Color.fromRGBO(20, 26, 20, 0.16 * (1 - 0.5 * hop)), dx: x + 2 + 12 * hop, dy: baseY + 6 + 18 * hop, deg: heading, scale: crouch * (1 - 0.2 * hop)),
        // dust kicked up on landing
        if (landT > 0 && landT < 0.6)
          Particles(t: landT, x: x + 23, y: baseY + 29, count: 6, every: 0.001, life: 0.5, vx: const (-70, 70), vy: const (-45, 45), seed: 4, style: const ParticleStyle(color: Color(0x40A89A80), size: 8, grow: 1.1)),
        Box(left: 0, top: 0, w: 46, h: 58, dx: x, dy: baseY - 10 * hop, deg: heading, scale: scale, children: [
          // legs, 3 per side, stepping
          Box(left: 0, top: 22, w: 16, h: 26, origin: Alignment.topRight, deg: leg, children: [
            for (final ly in const [0.0, 9.0, 18.0])
              Box(right: 0, top: ly, w: 16, h: 2.5, r: 2, color: Pal.ink, origin: Alignment.centerRight, deg: -20),
          ]),
          Box(left: 30, top: 22, w: 16, h: 26, origin: Alignment.topLeft, deg: leg, children: [
            for (final ly in const [0.0, 9.0, 18.0])
              Box(left: 0, top: ly, w: 16, h: 2.5, r: 2, color: Pal.ink, origin: Alignment.centerLeft, deg: 20),
          ]),

          // translucent underwings (revealed when the shell opens)
          Box(left: 5, top: 18, w: 17, h: 34, r: 10, color: Pal.wing, bw: 1, bc: wingBc, origin: Alignment.topRight, opacity: o.clamp(0.0, 1.0), scaleY: o.clamp(0.0, 1.0) * f, deg: 16 * o),
          Box(left: 24, top: 18, w: 17, h: 34, r: 10, color: Pal.wing, bw: 1, bc: wingBc, origin: Alignment.topLeft, opacity: o.clamp(0.0, 1.0), scaleY: o.clamp(0.0, 1.0) * f, deg: -16 * o),

          // antennae reach up from the head
          Box(left: 16, top: 0, w: 2, h: 9, r: 1, color: Pal.ink, origin: Alignment.bottomCenter, deg: -26 + antenna),
          Box(left: 28, top: 0, w: 2, h: 9, r: 1, color: Pal.ink, origin: Alignment.bottomCenter, deg: 26 + antenna * 0.8),

          // head at the top, centred on the seam (drawn before the shell so it overlaps)
          const Box(left: 12, top: 4, w: 22, h: 16, color: Color(0xFF23221F), bw: 2, radius: BorderRadius.vertical(top: Radius.circular(11), bottom: Radius.circular(5)), children: [
            Box(left: 4, top: 6, w: 4, h: 4, r: 2, color: Pal.paper),
            Box(right: 4, top: 6, w: 4, h: 4, r: 2, color: Pal.paper),
          ]),

          // shell halves meet at the seam under the head; hinged at the front, their
          // tails swing out like real elytra
          Box(
            left: 3,
            top: 14,
            w: 20,
            h: 40,
            color: _lady,
            bw: 2.5,
            radius: const BorderRadius.horizontal(left: Radius.circular(18), right: Radius.circular(4)),
            origin: Alignment.topRight,
            deg: o * 34,
            children: const [
              Box(left: 4, top: 8, w: 5, h: 5, r: 3, color: Pal.ink),
              Box(left: 8, top: 20, w: 5, h: 5, r: 3, color: Pal.ink),
              Box(left: 3, top: 30, w: 4, h: 4, r: 2, color: Pal.ink),
            ],
          ),
          Box(
            left: 23,
            top: 14,
            w: 20,
            h: 40,
            color: _ladyDk,
            bw: 2.5,
            radius: const BorderRadius.horizontal(right: Radius.circular(18), left: Radius.circular(4)),
            origin: Alignment.topLeft,
            deg: -o * 34,
            children: const [
              Box(right: 4, top: 8, w: 5, h: 5, r: 3, color: Pal.ink),
              Box(right: 8, top: 20, w: 5, h: 5, r: 3, color: Pal.ink),
              Box(right: 3, top: 30, w: 4, h: 4, r: 2, color: Pal.ink),
            ],
          ),
        ]),
      ]);
    });
  }
}
