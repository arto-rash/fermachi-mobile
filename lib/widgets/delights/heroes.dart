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
// Top-down seven-spot ladybug: walks in on a curve, stops, looks around,
// opens its shell and flutters, then lifts off and flies away.

class Ladybug extends StatefulWidget {
  const Ladybug({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Ladybug> createState() => _HeroLadybugState();
}

class _HeroLadybugState extends State<Ladybug> with TickerProviderStateMixin, DelightScene {
  static const _ms = 3400;
  static const _red = Color(0xFFD6473C), _redDark = Color(0xFFB8392F);
  late final clock = once(_ms, onDone: () => finish(widget.onDone));
  late final flap = loop(60, reverse: true);

  // Walk path (t in 0..0.36): an eased curve from off-screen left to the stop.
  Offset _walk(double u, double sw, double sh) {
    final x = -70 + (sw * 0.46 + 70) * u;
    final y = sh * 0.56 - math.sin(u * math.pi) * 46;
    return Offset(x, y);
  }

  @override
  Widget build(BuildContext context) {
    final sw = screenW(context), sh = screenH(context);
    return animate((_) {
      final t = clock.raw;
      final u = _win(t, 0, 0.36, Curves.easeOutCubic);
      var pos = _walk(u, sw, sh);
      // Heading from the path's tangent; settles facing right at the stop.
      final ahead = _walk((u + 0.01).clamp(0.0, 1.0), sw, sh);
      var heading = u < 0.995 ? math.atan2(ahead.dy - pos.dy, ahead.dx - pos.dx) * 180 / math.pi : 0.0;
      heading *= 1 - _win(t, 0.3, 0.4);

      // Legs tick with distance walked; still once stopped.
      final walked = u * (sw * 0.46 + 70);
      final step = math.sin(walked / 5) * 22 * (1 - _win(t, 0.34, 0.38));

      // Look around: head turns left, right, back.
      final look = seq(t, const [(0.40, 0), (0.46, -22), (0.52, 22), (0.57, 0)]);

      // Shell opens, wings flutter, then lift-off.
      final open = _win(t, 0.58, 0.64, const BackOut(1.4));
      final lift = _win(t, 0.72, 1, Curves.easeInCubic);
      final hover = _win(t, 0.64, 0.72);
      pos = pos + Offset(sw * 0.7 * lift, -sh * 0.32 * lift - 4 * hover + math.sin(t * math.pi * 14) * 2 * hover);
      final scale = 1 + 0.35 * lift + 0.06 * hover;
      final altitude = (0.15 * hover + lift).clamp(0.0, 1.0);
      final wing = 26 + 18 * flap.value;

      Widget leg(double left, double top, double base, double phase) =>
          Box(left: left, top: top, w: 12, h: 2.6, r: 1.3, color: Pal.ink, deg: base + step * phase, origin: base < 0 ? Alignment.centerLeft : Alignment.centerLeft);

      // Shell halves are drawn as upper and lower halves of an ellipse, each
      // hinged at the front (by the head), so they swing apart like wing cases.
      Widget half({required bool upper}) {
        final spots = upper ? const [Offset(10, 8), Offset(22, 4), Offset(24, 13)] : const [Offset(10, 6), Offset(22, 11), Offset(24, 2)];
        return Box(
          left: 4,
          top: upper ? 3 : 23,
          w: 44,
          h: 20,
          color: _red,
          bw: 2,
          radius: upper
              ? const BorderRadius.only(topLeft: Radius.elliptical(22, 20), topRight: Radius.elliptical(22, 20))
              : const BorderRadius.only(bottomLeft: Radius.elliptical(22, 20), bottomRight: Radius.elliptical(22, 20)),
          deg: (upper ? 1 : -1) * 34 * open,
          origin: upper ? Alignment.bottomRight : Alignment.topRight,
          clip: true,
          children: [
            for (final s in spots) Box(left: s.dx, top: s.dy, w: 7, h: 7, r: 4, color: Pal.ink),
            Box(left: 0, top: upper ? 14 : 0, w: 44, h: 6, color: _redDark, opacity: 0.35),
          ],
        );
      }

      // Hind wings unfold from under the shell: long, translucent, hinged at
      // the front and swept back and out, beating fast once open.
      Widget wingPair() => Box(left: 0, top: 0, w: 56, h: 46, opacity: open, children: [
            Box(left: -8, top: 2, w: 48, h: 18, r: 9, color: Pal.wing, bw: 1.3, deg: -wing * open, origin: Alignment.centerRight, children: const [
              Box(left: 8, top: 8, w: 30, h: 1.2, color: Color(0x662B2A26)),
            ]),
            Box(left: -8, top: 26, w: 48, h: 18, r: 9, color: Pal.wing, bw: 1.3, deg: wing * open, origin: Alignment.centerRight, children: const [
              Box(left: 8, top: 8, w: 30, h: 1.2, color: Color(0x662B2A26)),
            ]),
          ]);

      return DelightLayer(children: [
        // Shadow: tight under the bug on the ground, falls away as it rises.
        Box(
          left: pos.dx + 6 - 20 * altitude,
          top: pos.dy + 8 + 60 * altitude,
          w: 46,
          h: 38,
          r: 23,
          color: Color.fromRGBO(20, 26, 20, 0.16 * (1 - 0.8 * altitude)),
          scale: 1 - 0.35 * altitude,
        ),
        Box(left: pos.dx, top: pos.dy, w: 60, h: 46, deg: heading, scale: scale, children: [
          // legs (three a side)
          leg(14, 1, -120, 1), leg(24, 0, -95, -1), leg(34, 1, -70, 1),
          leg(14, 43, 120, -1), leg(24, 44, 95, 1), leg(34, 43, 70, -1),
          // body beneath the shell (small, so the open wings read, not a black blob)
          const Box(left: 14, top: 13, w: 28, h: 20, r: 10, color: Color(0xFF4A4640)),
          wingPair(),
          half(upper: true),
          half(upper: false),
          // pronotum: black band with two white patches
          const Box(left: 40, top: 9, w: 11, h: 28, r: 6, color: Pal.ink, children: [
            Box(left: 3, top: 4, w: 5, h: 5, r: 3, color: Color(0xFFF4F1E8)),
            Box(left: 3, top: 19, w: 5, h: 5, r: 3, color: Color(0xFFF4F1E8)),
          ]),
          // head (turns to look around), eyes and antennae
          Box(left: 47, top: 13, w: 13, h: 20, deg: look, origin: Alignment.centerLeft, children: const [
            Box(left: 0, top: 0, w: 13, h: 20, r: 7, color: Pal.ink),
            Box(left: 7, top: 3, w: 3.5, h: 3.5, r: 2, color: Colors.white),
            Box(left: 7, top: 13.5, w: 3.5, h: 3.5, r: 2, color: Colors.white),
            Box(left: 10, top: 1, w: 9, h: 2, r: 1, color: Pal.ink, deg: -30, origin: Alignment.centerLeft),
            Box(left: 10, top: 17, w: 9, h: 2, r: 1, color: Pal.ink, deg: 30, origin: Alignment.centerLeft),
          ]),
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
