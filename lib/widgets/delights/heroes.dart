// Redesigned heroes: the watering can, the ladybug and the sunflower. Calm,
// readable, one clear idea each. Every delight runs off one master clock and
// draws each frame as a pure function of its progress.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'kit.dart';

const _soil = Color(0xFF7A4A28);
const _soilDark = Color(0xFF5F3A20);
const _leaf = Color(0xFF5FB83D);
const _stem = Color(0xFF3F9A4A);

/// Progress through the window [a, b] of a 0..1 clock, eased.
double _win(double t, double a, double b, [Curve curve = Curves.easeInOutCubic]) => curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

// ============================================================ Watering can
// A round-bodied can glides in, tips gently, and a soft shower of drops falls
// from its rose onto three sprouts, which perk up one after another.

class WateringCan extends StatefulWidget {
  const WateringCan({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<WateringCan> createState() => _HeroWateringCanState();
}

class _HeroWateringCanState extends State<WateringCan> with TickerProviderStateMixin, DelightScene {
  static const _ms = 3400;
  static const _green = Color(0xFF3A945A), _greenDark = Color(0xFF2F7D4B), _shine = Color(0xFF6BBF86);
  static const _water = Color(0xFF7FD0F0), _waterDark = Color(0xFF2C7FA3);
  static const _sceneW = 280.0, _sceneH = 250.0, _soilTop = 250.0 - 26;
  // The can's pivot (body centre) at rest, in scene coordinates.
  static const _c0 = Offset(96, 78);
  // The rose's face, relative to the can group's centre (group is 130x110).
  static const _roseLocal = Offset(139.5 - 65, 35.1 - 55);
  static const _sprouts = [170.0, 205.0, 240.0];

  late final clock = once(_ms, onDone: () => finish(widget.onDone));

  double _tilt(double t) =>
      38 * _win(t, 0.26, 0.38) * (1 - _win(t, 0.80, 0.88)) + math.sin(t * math.pi * 10) * 1.2 * _win(t, 0.4, 0.45) * (1 - _win(t, 0.76, 0.8));

  Offset _canShift(double t, double sw) {
    final enter = _win(t, 0, 0.22, Curves.easeOutCubic);
    final leave = _win(t, 0.88, 1, Curves.easeInCubic);
    return Offset(-sw * 0.6 * (1 - enter) + sw * 0.7 * leave, -30 * (1 - enter) - 60 * leave);
  }

  /// World position of the rose face at time t, following the can's tilt.
  Offset _rose(double t, double sw) {
    final a = rad(_tilt(t));
    final r = Offset(_roseLocal.dx * math.cos(a) - _roseLocal.dy * math.sin(a), _roseLocal.dx * math.sin(a) + _roseLocal.dy * math.cos(a));
    return _c0 + _canShift(t, sw) + r;
  }

  Widget _can(double t, double sw) {
    final s = _canShift(t, sw);
    return Box(
      left: _c0.dx - 65,
      top: _c0.dy - 55,
      w: 130,
      h: 110,
      dx: s.dx,
      dy: s.dy + math.sin(t * math.pi * 6) * 1.2 * (1 - _win(t, 0.2, 0.3)),
      deg: _tilt(t),
      children: [
        // Handle: an arch over the top (thick green stroke with an ink edge).
        Box(left: 18, top: 0, w: 58, h: 30, clip: true, children: const [
          Box(left: 0, top: 0, w: 58, h: 52, r: 26, bw: 9, bc: Pal.ink),
          Box(left: 2.5, top: 2.5, w: 53, h: 47, r: 23.5, bw: 4.5, bc: _green),
        ]),
        // Spout, rising from the lower front of the body.
        const Box(left: 92, top: 70, w: 58, h: 10, r: 5, color: _green, bw: 2.2, deg: -40, origin: Alignment.centerLeft),
        // Rose: a flat sprinkler face across the spout's tip (tip = 136.4, 37.7).
        const Box(left: 136.4 - 5, top: 37.7 - 12, w: 10, h: 24, r: 4, color: _greenDark, bw: 2.2, deg: -40, children: [
          Box(left: 5, top: 4, w: 2.4, h: 2.4, r: 2, color: Pal.ink),
          Box(left: 5, top: 10.5, w: 2.4, h: 2.4, r: 2, color: Pal.ink),
          Box(left: 5, top: 17, w: 2.4, h: 2.4, r: 2, color: Pal.ink),
        ]),
        // Body: a rounded barrel with a band and a highlight.
        const Box(left: 20, top: 26, w: 76, h: 62, r: 18, color: _green, bw: 2.6, clip: true, children: [
          Box(left: 0, top: 42, w: 76, h: 8, color: _greenDark),
          Box(left: 12, top: 8, w: 8, h: 30, r: 4, color: _shine),
        ]),
        // Top rim.
        const Box(left: 30, top: 21, w: 56, h: 9, r: 4.5, color: _greenDark, bw: 2.2),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final sw = screenW(context);
    return animate((_) {
      final t = clock.raw;
      final secs = t * _ms / 1000;
      const gravity = 520.0;

      // The shower: drops leave the rose between t 0.40 and 0.80, each with its
      // own spread, fall under gravity and leave a small ring where they land.
      final drops = <Widget>[];
      for (var i = 0; i < 34; i++) {
        final born = 0.40 + i * (0.40 / 34);
        final age = secs - born * _ms / 1000;
        if (age < 0) continue;
        final seed = (math.sin(i * 91.7) * 43758.5453) % 1;
        final spread = rad(14 + 64 * ((i * 0.618) % 1)); // a fan from ahead to straight down
        final heading = rad(_tilt(born)) + rad(-40) + spread;
        final speed = 45 + 45 * seed.abs();
        final o = _rose(born, sw) + Offset(math.cos(heading), math.sin(heading)) * 10;
        final vx = math.cos(heading) * speed, vy = math.sin(heading) * speed;
        // Time to reach the soil: solve o.y + vy*a + g/2*a^2 = soilTop.
        final disc = vy * vy + 2 * gravity * (_soilTop - o.dy);
        final land = (-vy + math.sqrt(math.max(0, disc))) / gravity;
        if (age < land) {
          final x = o.dx + vx * age, y = o.dy + vy * age + 0.5 * gravity * age * age;
          final dir = math.atan2(vy + gravity * age, vx) * 180 / math.pi;
          drops.add(Box(left: x - 2, top: y - 3.5, w: 4, h: 7, r: 3, color: _water, bw: 1, bc: _waterDark, deg: dir - 90));
        } else if (age < land + 0.3) {
          final k = (age - land) / 0.3;
          final lx = o.dx + vx * land;
          final rw = 4 + 12 * k;
          drops.add(Box(left: lx - rw / 2, top: _soilTop - 2 - rw * 0.12, w: rw, h: rw * 0.32, r: rw, bw: 1.2, bc: _waterDark, opacity: 1 - k));
        }
      }

      // A dark patch spreads where the water soaks in.
      final wet = _win(t, 0.5, 0.8) * (1 - _win(t, 0.92, 1));

      Widget sprout(int i) {
        final x = _sprouts[i];
        final perk = _win(t, 0.5 + i * 0.07, 0.64 + i * 0.07, const BackOut(1.8));
        final h = 12 + 16 * perk;
        final leafDeg = -70 + 45 * perk; // droopy → an upright V
        return Box(left: x - 20, top: _soilTop - 40, w: 40, h: 42, children: [
          Box(left: 18, bottom: 2, w: 4, h: h, r: 2, color: _stem),
          Box(left: 20 - 15, bottom: h - 2, w: 15, h: 8, r: 8, color: _leaf, bw: 1.6, deg: leafDeg, origin: Alignment.centerRight),
          Box(left: 20, bottom: h - 2, w: 15, h: 8, r: 8, color: _leaf, bw: 1.6, deg: -leafDeg, origin: Alignment.centerLeft),
        ]);
      }

      final fadeOut = 1 - _win(t, 0.9, 1);
      return DelightLayer(alignment: Alignment.center, children: [
        Box(w: _sceneW, h: _sceneH, opacity: fadeOut * _win(t, 0, 0.08), children: [
          // Soil bed with the wet patch.
          Box(left: 120, top: _soilTop, w: 150, h: 26, radius: const BorderRadius.vertical(top: Radius.circular(14)), color: _soil, bw: 2.6, clip: true, children: [
            Box(left: 30, top: 0, w: 110, h: 10, r: 5, color: _soilDark, opacity: wet, scaleX: 0.5 + 0.5 * wet),
          ]),
          for (var i = 0; i < 3; i++) sprout(i),
          ...drops,
          _can(t, sw),
        ]),
      ]);
    });
  }
}

// ============================================================ Ladybug
// The original ladybug (straight port of the RN one), restored at the owner's
// request: it scuttles across, pops its shell open and flutters mid-way.

// ---- Ladybug: scuttles across, pops its shell open and flutters mid-way -----
const _lady = Color(0xFFD6473C);
const _ladyDk = Color(0xFFB8392F);

/// Elytra open + flutter during the middle of the crossing.
double _openAmt(double v) {
  final a = (v - 0.4) / 0.22;
  if (a <= 0 || a >= 1) return 0;
  return math.sin(a * math.pi);
}

class Ladybug extends StatefulWidget {
  const Ladybug({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Ladybug> createState() => _LadybugState();
}

class _LadybugState extends State<Ladybug> with TickerProviderStateMixin, DelightScene {
  late final legs = loop(150, curve: Curves.easeInOutQuad, reverse: true); // scuttle
  late final p = once(3600, curve: Curves.easeInOutQuad, onDone: () => finish(widget.onDone)); // crawl across

  @override
  Widget build(BuildContext context) {
    final sw = screenW(context), sh = screenH(context);
    return animate((_) {
      final pv = p.value, lv = legs.value;
      final x = interp(pv, const [0, 1], [-90, sw + 90]);
      final bob = math.sin(pv * math.pi * 16) * 2.5;
      final o = _openAmt(pv);
      final f = 0.55 + 0.45 * math.sin(lv * math.pi * 2);
      const wingBc = Color(0x662B2A26);
      return DelightLayer(children: [
        Box(left: 0, top: 0, w: 46, h: 58, dx: x, dy: sh * 0.55 + bob, deg: math.sin(pv * math.pi * 8) * 3, children: [
          // legs, 3 per side, sticking out and scuttling
          Box(left: 0, top: 22, w: 16, h: 26, origin: Alignment.topRight, deg: (lv - 0.5) * 30, children: [
            for (final ly in const [0.0, 9.0, 18.0])
              Box(right: 0, top: ly, w: 16, h: 2.5, r: 2, color: Pal.ink, origin: Alignment.centerRight, deg: -20),
          ]),
          Box(left: 30, top: 22, w: 16, h: 26, origin: Alignment.topLeft, deg: (0.5 - lv) * 30, children: [
            for (final ly in const [0.0, 9.0, 18.0])
              Box(left: 0, top: ly, w: 16, h: 2.5, r: 2, color: Pal.ink, origin: Alignment.centerLeft, deg: 20),
          ]),

          // translucent underwings (revealed when the shell opens)
          Box(left: 5, top: 18, w: 17, h: 34, r: 10, color: Pal.wing, bw: 1, bc: wingBc, origin: Alignment.topRight, opacity: o, scaleY: o * f),
          Box(left: 24, top: 18, w: 17, h: 34, r: 10, color: Pal.wing, bw: 1, bc: wingBc, origin: Alignment.topLeft, opacity: o, scaleY: o * f),

          // antennae reach up from the head
          const Box(left: 16, top: 0, w: 2, h: 9, r: 1, color: Pal.ink, origin: Alignment.bottomCenter, deg: -26),
          const Box(left: 28, top: 0, w: 2, h: 9, r: 1, color: Pal.ink, origin: Alignment.bottomCenter, deg: 26),

          // head at the top, centred on the seam (drawn before the shell so it overlaps)
          const Box(left: 12, top: 4, w: 22, h: 16, color: Color(0xFF23221F), bw: 2, radius: BorderRadius.vertical(top: Radius.circular(11), bottom: Radius.circular(5)), children: [
            Box(left: 4, top: 6, w: 4, h: 4, r: 2, color: Pal.paper),
            Box(right: 4, top: 6, w: 4, h: 4, r: 2, color: Pal.paper),
          ]),

          // shell halves meet at the vertical seam under the head, open outward
          Box(
            left: 3,
            top: 14,
            w: 20,
            h: 40,
            color: _lady,
            bw: 2.5,
            radius: const BorderRadius.horizontal(left: Radius.circular(18), right: Radius.circular(4)),
            origin: Alignment.centerRight,
            deg: -o * 58,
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
            origin: Alignment.centerLeft,
            deg: o * 58,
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

// ============================================================ Sunflower
// A clean flower: the stem grows, two broad leaves unfold, the head rises and
// a single ring of petals opens in a wave around a seeded centre.

class SunflowerGrow extends StatefulWidget {
  const SunflowerGrow({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<SunflowerGrow> createState() => _HeroSunflowerState();
}

class _HeroSunflowerState extends State<SunflowerGrow> with TickerProviderStateMixin, DelightScene {
  static const _ms = 3400;
  static const _petal = Color(0xFFF4C430), _petalDark = Color(0xFFE8A92A);
  static const _disc = Color(0xFF6B4323), _seed = Color(0xFF3F2614);
  static const _w = 220.0, _h = 280.0, _groundY = 280.0 - 22, _stemLen = 150.0;
  static const _petals = 14;
  late final clock = once(_ms, onDone: () => finish(widget.onDone));

  @override
  Widget build(BuildContext context) => animate((_) {
        final t = clock.raw;
        final grow = _win(t, 0.06, 0.42, Curves.easeOutCubic);
        final stemH = math.max(6.0, _stemLen * grow);
        final head = _win(t, 0.36, 0.5, const BackOut(1.5));
        final sway = math.sin((t - 0.62) * math.pi * 2 * 1.1) * 2.5 * _win(t, 0.6, 0.7);
        final breathe = 1 + 0.02 * math.sin(t * math.pi * 6) * _win(t, 0.7, 0.75);
        final fade = 1 - _win(t, 0.9, 1);
        final soilIn = _win(t, 0, 0.08, const BackOut(1.6));
        const cx = _w / 2;
        final headY = _groundY - stemH;

        Widget leaf({required bool left, required double at, required double start}) {
          final k = _win(t, start, start + 0.14, const BackOut(1.6));
          if (k <= 0 || stemH < at) return const SizedBox.shrink();
          return Box(
            left: left ? cx - 50 + 2 : cx - 2,
            top: _groundY - at - 11,
            w: 50,
            h: 22,
            r: 22,
            color: _leaf,
            bw: 2,
            deg: left ? 24 : -24,
            origin: left ? Alignment.centerRight : Alignment.centerLeft,
            scale: k,
            children: [Box(left: left ? 10 : 6, top: 10, w: 34, h: 2, r: 1, color: const Color(0xFF3F8F3A))],
          );
        }

        // Seeds on a golden-angle spiral, the way real sunflower seeds sit.
        final seeds = <Widget>[
          for (var k = 1; k <= 26; k++)
            () {
              final a = k * 137.508 * math.pi / 180;
              final r = 3.4 * math.sqrt(k);
              return Box(left: 23 + r * math.cos(a) - 1.8, top: 23 + r * math.sin(a) - 1.8, w: 3.6, h: 3.6, r: 2, color: _seed);
            }(),
        ];

        final petals = <Widget>[
          for (var i = 0; i < _petals; i++)
            () {
              final open = _win(t, 0.46 + i * 0.012, 0.6 + i * 0.012, const BackOut(1.7));
              return Box(left: 0, top: 0, w: 110, h: 110, deg: i * 360 / _petals, children: [
                Box(
                  left: 55 - 9,
                  top: 6,
                  w: 18,
                  h: 36,
                  r: 9,
                  color: i.isEven ? _petal : _petalDark,
                  bw: 2,
                  scale: open,
                  origin: Alignment.bottomCenter,
                ),
              ]);
            }(),
        ];

        return DelightLayer(alignment: Alignment.center, children: [
          Box(w: _w, h: _h, opacity: fade, children: [
            // Stem, leaves and head sway together from the ground.
            Box(left: 0, top: 0, w: _w, h: _h, deg: sway, origin: Alignment(0, _groundY / _h * 2 - 1), children: [
              Box(left: cx - 5, top: headY, w: 10, h: stemH + 4, r: 5, color: _stem, bw: 2),
              leaf(left: true, at: 52, start: 0.2),
              leaf(left: false, at: 88, start: 0.27),
              Box(left: cx - 55, top: headY - 55, w: 110, h: 110, scale: head * breathe, children: [
                ...petals,
                Box(left: 55 - 24, top: 55 - 24, w: 48, h: 48, r: 24, color: _disc, bw: 2.4, clip: true, children: [
                  Box(left: 0, top: 0, w: 46, h: 46, children: seeds),
                ]),
              ]),
            ]),
            // Soil mound in front of the stem's base.
            Box(left: cx - 60, top: _groundY - 4, w: 120, h: 26, radius: const BorderRadius.vertical(top: Radius.circular(14)), color: _soil, bw: 2.6, scaleY: soilIn, origin: Alignment.bottomCenter),
          ]),
        ]);
      });
}
