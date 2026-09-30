// Delights of group C: Pumpkin, Mushrooms, Wheat, SeedSprout, HoneyDrip,
// SunflowerGrow, plus LeafBurst and GrowingPlant. First ported from the RN
// app (components/Delights.tsx, LeafBurst.tsx, GrowingPlant.tsx), then pushed
// further with classic animation principles: anticipation, squash & stretch,
// follow-through, overlapping action and secondary motion.
//
// How they are built: each delight runs ONE linear master clock (`once()` over
// its whole duration, which also calls finish). Every move is a pure function
// of the elapsed milliseconds, cut into beats with `_seg` / `seq` and shaped by
// a curve (SpringOut for settles, BackOut for pops). Idle motion (sway,
// breathing) is a sine of the same clock, so screenshots are deterministic and
// no timer outlives the delight.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'kit.dart';
import 'pool.dart';

const _soil = Color(0xFF7A4A28);
const _soilDk = Color(0xFF5A3419);
const _seedBrown = Color(0xFF8A5A2B);
const _dust = Color(0xFFD9C8A6);

/// Progress of the beat [a]..[b] (ms), shaped by [c]. 0 before, 1 after.
double _seg(double ms, double a, double b, [Curve c = Curves.linear]) {
  if (ms <= a) return 0;
  if (ms >= b) return 1;
  return c.transform((ms - a) / (b - a));
}

/// A decaying wobble kicked at [t0] (ms): 0 before, rings and dies out.
/// Follow-through for stems, caps and tendrils after an impact.
double _wob(double ms, double t0, {double decay = 180, double hz = 4}) {
  if (ms <= t0) return 0;
  final d = ms - t0;
  return math.exp(-d / decay) * math.sin(d / 1000 * math.pi * 2 * hz);
}

/// A sine of time in seconds, for idle sway and breathing.
double _wave(double s, double period, [double phase = 0]) => math.sin(s / period * math.pi * 2 + phase);

double _lerp(double a, double b, double t) => a + (b - a) * t;

/// A master clock for a delight lasting [ms] that finishes it at the end.
extension on DelightScene {
  Timeline clock(int ms, VoidCallback? onDone) => once(ms, onDone: () => finish(onDone));
}

/// A burst of soil crumbs thrown up by something breaking the ground.
Widget _crumbs(double s, double x, double y, {int seed = 1, int count = 6, double spread = 70, Color color = _soilDk}) => Particles(
      t: s,
      x: x,
      y: y,
      count: count,
      every: 0.006,
      until: 0.04,
      life: 0.6,
      vx: (-spread, spread),
      vy: (-200, -90),
      gravity: 720,
      seed: seed,
      style: ParticleStyle(color: color, size: 5.5, grow: 0),
    );

// ---- Pumpkin: drops in, squashes on landing, hops once, rocks, jumps out ------
const _pumpkin = Color(0xFFE8772E);
const _pumpkinDk = Color(0xFFCF5F1C);
const _pumpkinStem = Color(0xFF6B4A2A);
const _pumpkinVine = Color(0xFF5FA838);

class Pumpkin extends StatefulWidget {
  const Pumpkin({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Pumpkin> createState() => _PumpkinState();
}

class _PumpkinState extends State<Pumpkin> with TickerProviderStateMixin, DelightScene {
  static const _total = 3160;
  late final Timeline t;

  @override
  void initState() {
    super.initState();
    t = clock(_total, widget.onDone);
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final ms = t.raw * _total, s = ms / 1000;
        // Fall in (accelerating), land at 380, a small hop 520..760.
        var lift = 170 * (1 - _seg(ms, 0, 380, Curves.easeInQuad));
        if (ms > 520 && ms < 760) lift += 20 * math.sin((ms - 520) / 240 * math.pi);
        // Exit: crouch (anticipation), then jump up and away.
        final jump = _seg(ms, 2860, 3160, Curves.easeInCubic);
        lift += 150 * jump;
        // Stretch while falling, squash on each landing, crouch before the jump.
        final v = seq(ms, const [
          (0, -0.3), (350, -0.8), (410, 1.3), (500, -0.45), (620, -0.15), (770, 0.7), (850, -0.15), (940, 0.05), (1020, 0),
          (2700, 0), (2850, 1.0), (2940, -0.9), (3160, -0.4),
        ]);
        final (sx, sy) = squash(v, amount: 0.2);
        final breathe = 1 + 0.018 * _wave(s, 1.3) * _seg(ms, 1000, 1300);
        final rock = 3.2 * _wave(s - 1.0, 2.1) * _seg(ms, 1000, 1500);
        // Stem and tendril ring after each impact, the tendril a beat later.
        final kick = _wob(ms, 400) + 0.5 * _wob(ms, 770);
        final kickLate = _wob(ms, 450, decay: 240) + 0.5 * _wob(ms, 820, decay: 240);
        final opacity = _seg(ms, 0, 120) * (1 - _seg(ms, 2980, 3160));
        return DelightLayer(alignment: Alignment.center, children: [
          Box(w: 160, h: 140, opacity: opacity, children: [
            GroundShadow(left: 22, bottom: 4, w: 116, altitude: lift / 170, opacity: 1 - jump),
            // dust kicked out on both landings
            for (final (i, at) in const [(0, 0.40), (1, 0.77)].indexed) ...[
              Particles(t: s - at.$2, x: 34, y: 128, count: 5 - i * 2, every: 0.01, until: 0.05, life: 0.5, vx: (-110, -40), vy: (-50, -10), gravity: 60, seed: 3 + i, style: const ParticleStyle(color: _dust, size: 10, grow: 1.2)),
              Particles(t: s - at.$2, x: 126, y: 128, count: 5 - i * 2, every: 0.01, until: 0.05, life: 0.5, vx: (40, 110), vy: (-50, -10), gravity: 60, seed: 7 + i, style: const ParticleStyle(color: _dust, size: 10, grow: 1.2)),
            ],
            Box(
              bottom: 10,
              left: 15,
              w: 130,
              h: 118,
              origin: Alignment.bottomCenter,
              dy: -lift,
              deg: rock,
              scaleX: sx * (2 - breathe),
              scaleY: sy * breathe,
              children: [
                // stem
                Box(top: 8, left: 60, w: 9, h: 20, color: _pumpkinStem, bw: 2, r: 3, origin: Alignment.bottomCenter, deg: -8 + 14 * kick - rock * 0.8),
                // curly tendril (a half ring)
                Box(top: 6, left: 72, w: 14, h: 14, deg: 20 + 40 * kickLate - rock * 1.5, origin: Alignment.bottomLeft, children: [
                  Positioned.fill(child: CustomPaint(painter: _TendrilPainter())),
                ]),
                // body: side lobes then a wider centre lobe for the ridges
                const Box(bottom: 0, left: 8, w: 56, h: 78, r: 30, color: _pumpkinDk, bw: 2.5),
                const Box(bottom: 0, right: 8, w: 56, h: 78, r: 30, color: _pumpkinDk, bw: 2.5),
                const Box(bottom: 0, left: 26, w: 78, h: 88, r: 40, color: _pumpkin, bw: 2.5),
                // ridge lines on the centre lobe
                const Box(bottom: 10, left: 49, w: 2.5, h: 66, color: _pumpkinDk, opacity: 0.7, r: 2),
                const Box(bottom: 10, left: 79, w: 2.5, h: 66, color: _pumpkinDk, opacity: 0.7, r: 2),
                // highlight
                const Box(bottom: 52, left: 40, w: 16, h: 11, r: 6, color: Color(0x59FFFFFF)),
              ],
            ),
          ]),
        ]);
      });
}

/// A half ring from the top-right diagonal, over the top and left, to the
/// bottom-left diagonal.
class _TendrilPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const bw = 2.5;
    final rect = (Offset.zero & size).deflate(bw / 2);
    canvas.drawArc(
      rect,
      -math.pi / 4,
      -math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = bw
        ..color = _pumpkinVine,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---- Mushrooms: the soil heaves, then each mushroom pops out and wobbles -----
const _mushCap = Color(0xFFB07A45);
const _mushCapDk = Color(0xFF946134);
const _mushStem = Color(0xFFF1EAD6);

class _Mush {
  const _Mush(this.x, this.capW, this.capH, this.stemW, this.stemH, this.delay);
  final double x, capW, capH, stemW, stemH;

  /// Start of this mushroom's beat (ms).
  final double delay;
  double get h => capH + stemH;
}

const _mushSet = [
  _Mush(100, 46, 26, 16, 22, 150),
  _Mush(142, 34, 20, 12, 16, 450),
  _Mush(60, 30, 18, 11, 15, 700),
];
const _mushGround = 124.0; // soil line, from the container top

class Mushrooms extends StatefulWidget {
  const Mushrooms({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Mushrooms> createState() => _MushroomsState();
}

class _MushroomsState extends State<Mushrooms> with TickerProviderStateMixin, DelightScene {
  static const _total = 3420;
  late final Timeline t;

  @override
  void initState() {
    super.initState();
    t = clock(_total, widget.onDone);
  }

  // Anticipation: the soil heaves up and trembles before the pop.
  Widget _mound(_Mush m, double ms) {
    final t0 = m.delay;
    final e0 = 2700 + (2 - _mushSet.indexOf(m)) * 110.0;
    final k = seq(ms, [(t0, 0), (t0 + 200, 0.9), (t0 + 250, 1.2), (t0 + 420, 0.4), (e0, 0.4), (e0 + 120, 0.8), (e0 + 400, 0)]);
    final shake = ms > t0 && ms < t0 + 250 ? math.sin(ms * 0.11) * 1.4 : 0.0;
    final w = m.capW * 0.95;
    return Box(
      left: m.x - w / 2,
      top: _mushGround - 12,
      w: w,
      h: 16,
      color: _soil,
      bw: 2.5,
      radius: const BorderRadius.vertical(top: Radius.circular(12)),
      origin: Alignment.bottomCenter,
      dx: shake,
      scaleY: k,
      opacity: k > 0.02 ? 1 : 0,
    );
  }

  Widget _mushroom(_Mush m, int i, double ms, double s) {
    final t0 = m.delay;
    // Pop out with a spring, then sink back (reverse order) at the end.
    final rise = _seg(ms, t0 + 220, t0 + 620, const SpringOut(bounce: 0.45, cycles: 1.6));
    final e0 = 2700 + (2 - i) * 110.0;
    final sink = _seg(ms, e0 + 110, e0 + 400, Curves.easeInCubic);
    final dy = (1 - rise) * (m.h + 8) + sink * (m.h + 10);
    // Stretch on the way up, squash as it lands, stretch before sinking.
    final v = seq(ms, [(t0 + 220, 0), (t0 + 300, -0.9), (t0 + 460, 0.7), (t0 + 560, -0.25), (t0 + 660, 0), (e0, 0), (e0 + 110, 0.5), (e0 + 220, -0.6)]);
    final (sx, sy) = squash(v, amount: 0.22);
    // The cap overlaps: it keeps wobbling after the stem stops.
    final capDeg = (i.isEven ? 1 : -1) * 12 * _wob(ms, t0 + 440, decay: 170, hz: 3.2);
    final capBreathe = 1 + 0.035 * _wave(s, 1.2, i * 1.7);
    return Box(
      bottom: -6,
      left: m.x - m.capW / 2,
      w: m.capW,
      h: m.h + 6,
      center: true,
      origin: Alignment.bottomCenter,
      dy: dy,
      scaleX: sx,
      scaleY: sy,
      children: [
        Box(bottom: 0, w: m.stemW, h: m.stemH + 12, color: _mushStem, bw: 2, r: m.stemW / 2),
        Box(
          bottom: m.stemH + 6,
          w: m.capW,
          h: m.capH,
          color: _mushCap,
          bw: 2.5,
          origin: Alignment.bottomCenter,
          deg: capDeg,
          scaleX: capBreathe,
          scaleY: 2 - capBreathe,
          radius: BorderRadius.only(
            topLeft: Radius.circular(m.capW / 2),
            topRight: Radius.circular(m.capW / 2),
            bottomLeft: const Radius.circular(6),
            bottomRight: const Radius.circular(6),
          ),
          clip: true,
          center: true,
          children: [
            // darker gills band along the underside
            Box(bottom: 0, w: m.capW, h: 5, color: _mushCapDk),
            // soft highlight on the cap
            Box(top: 4, left: 6, w: m.capW * 0.32, h: 5, r: 3, color: const Color(0x47FFFFFF)),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final ms = t.raw * _total, s = ms / 1000;
        final opacity = _seg(ms, 0, 150) * (1 - _seg(ms, 3180, 3420));
        return DelightLayer(alignment: Alignment.center, children: [
          Box(w: 200, h: 150, opacity: opacity, children: [
            for (final m in _mushSet) _mound(m, ms),
            const Box(
              top: _mushGround,
              left: 12,
              w: 176,
              h: 26,
              color: _soil,
              bw: 2.5,
              radius: BorderRadius.vertical(top: Radius.circular(14)),
            ),
            // mushrooms live above the soil line so they rise out of the ground
            Box(left: 0, top: 0, w: 200, h: _mushGround + 1.5, clip: true, children: [
              for (final (i, m) in _mushSet.indexed) _mushroom(m, i, ms, s),
            ]),
            for (final (i, m) in _mushSet.indexed) _crumbs(s - (m.delay + 240) / 1000, m.x, _mushGround, seed: 11 + i, spread: 60),
          ]),
        ]);
      });
}

// ---- Wheat: stalks spring up, sway with a travelling wave, a gust blows chaff -
const _wheat = Color(0xFFE0B84A);
const _wheatDk = Color(0xFFC0942A);
const _wheatStalk = Color(0xFF7FA05A);
const _wheatX = [-30.0, -11.0, 9.0, 28.0];

class Wheat extends StatefulWidget {
  const Wheat({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Wheat> createState() => _WheatState();
}

class _WheatState extends State<Wheat> with TickerProviderStateMixin, DelightScene {
  static const _total = 2860;
  late final Timeline t;

  @override
  void initState() {
    super.initState();
    t = clock(_total, widget.onDone);
  }

  Widget _stalk(double x, int i, double ms, double s, double gust) {
    final h = 96.0 + (i % 2) * 16;
    // Grow in with a springy overshoot; bow down and shrink out at the end.
    final grow = _seg(ms, 40 + i * 80, 600 + i * 80, const SpringOut(bounce: 0.4, cycles: 1.6));
    final out = _seg(ms, 2380 + (3 - i) * 50, 2700 + (3 - i) * 50, const BackIn(1.6));
    // A wave travels across the field (per-stalk phase), stronger in the gust.
    final amp = 4.5 + 4 * gust;
    final phase = -i * 0.6;
    final stalkDeg = amp * _wave(s, 1.7, phase) + gust * 7 + out * 20;
    // The heavy ear lags behind the stalk (follow-through).
    final earDeg = 0.7 * amp * _wave(s, 1.7, phase - 1.0) + gust * 5;
    return Box(
      bottom: 10,
      left: 75 + x - 8,
      w: 16,
      h: h,
      center: true,
      origin: Alignment.bottomCenter,
      deg: stalkDeg * math.min(1, grow),
      scaleY: grow * (1 - out),
      children: [
        Box(top: 28, w: 3, h: h - 28, color: _wheatStalk, bw: 1),
        Box(top: -10, w: 16, h: 40, origin: const Alignment(0, 0.4), deg: earDeg, center: true, children: [
          // awns
          for (final a in const [-22.0, 0.0, 22.0]) Box(top: 0, w: 1.5, h: 13, color: _wheatDk, origin: Alignment.bottomCenter, deg: a),
          Box(top: 10, w: 14, h: 28, r: 7, color: _wheat, bw: 2, children: [
            for (var k = 0; k < 3; k++) ...[
              Box(left: 2, top: 6.0 + k * 6, w: 5, h: 1.6, color: Pal.ink, opacity: 0.45, deg: 35),
              Box(left: 6, top: 6.0 + k * 6, w: 5, h: 1.6, color: Pal.ink, opacity: 0.45, deg: -35),
            ],
          ]),
        ]),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final ms = t.raw * _total, s = ms / 1000;
        final gust = seq(ms, const [(1000, 0), (1350, 1), (1850, 0.25), (2300, 0)]);
        final opacity = _seg(ms, 0, 200) * (1 - _seg(ms, 2560, 2860));
        return DelightLayer(alignment: Alignment.center, children: [
          Box(w: 150, h: 150, opacity: opacity, children: [
            // tuft of ground the stalks stand in
            const Box(bottom: 4, left: 30, w: 90, h: 12, r: 8, color: Color(0x2E7FA05A)),
            for (final (i, x) in _wheatX.indexed) _stalk(x, i, ms, s, gust),
            // chaff blown off the ears by the gust
            for (final (i, x) in _wheatX.indexed)
              Particles(
                t: s - 1.15 - i * 0.07,
                x: 75 + x + 6,
                y: 150 - 10 - 96 - (i % 2) * 16 + 10,
                count: 3,
                every: 0.14,
                until: 0.4,
                life: 0.9,
                vx: (60, 130),
                vy: (-30, 5),
                gravity: 50,
                seed: 21 + i,
                style: const ParticleStyle(color: _wheatDk, size: 4, grow: 0),
              ),
          ]),
        ]);
      });
}

// ---- SeedSprout: a seed drops and settles in, the soil heaves, a shoot pushes
// up hooked, straightens, and two leaves unfurl one after the other ----------
class SeedSprout extends StatefulWidget {
  const SeedSprout({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<SeedSprout> createState() => _SeedSproutState();
}

class _SeedSproutState extends State<SeedSprout> with TickerProviderStateMixin, DelightScene {
  static const _total = 3060;
  late final Timeline t;

  @override
  void initState() {
    super.initState();
    t = clock(_total, widget.onDone);
  }

  Widget _leaf({required bool left, required double u, required double flutter}) {
    final open = left ? _lerp(12, -38, u) : _lerp(-12, 38, u);
    return Box(
      top: -4,
      left: left ? -22 : null,
      right: left ? null : -22,
      w: 30,
      h: 18,
      color: Pal.leaf,
      bw: 2,
      radius: left
          ? const BorderRadius.only(topLeft: Radius.circular(18), bottomRight: Radius.circular(18), topRight: Radius.circular(4), bottomLeft: Radius.circular(4))
          : const BorderRadius.only(topRight: Radius.circular(18), bottomLeft: Radius.circular(18), topLeft: Radius.circular(4), bottomRight: Radius.circular(4)),
      origin: left ? Alignment.bottomRight : Alignment.bottomLeft,
      opacity: (u * 4).clamp(0.0, 1.0),
      scale: 0.15 + 0.85 * u,
      deg: open + flutter,
    );
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final ms = t.raw * _total, s = ms / 1000;
        // Seed: falls (stretching), squashes on impact, wiggles, sinks in.
        final fall = _seg(ms, 0, 450, Curves.easeInQuad);
        final sinkIn = _seg(ms, 760, 1000, Curves.easeInOutCubic);
        final sv = seq(ms, const [(0, -0.2), (420, -0.9), (470, 1.3), (560, -0.4), (650, 0.2), (740, 0)]);
        final (ssx, ssy) = squash(sv, amount: 0.25);
        // Soil heaves before the shoot breaks through.
        final mound = seq(ms, const [(900, 0), (1100, 1), (1170, 1.25), (1380, 0.5)]);
        final shake = ms > 950 && ms < 1170 ? math.sin(ms * 0.12) * 1.3 : 0.0;
        // Shoot: springs up, starts hooked and straightens with follow-through.
        final grow = _seg(ms, 1150, 1650, const SpringOut(bounce: 0.35, cycles: 1.5));
        final hook = -20 * (1 - _seg(ms, 1250, 1850, const SpringOut(bounce: 0.5)));
        final idle = _seg(ms, 1900, 2300);
        final sway = 2.5 * _wave(s, 1.8) * idle;
        final ul = _seg(ms, 1450, 2000, const SpringOut(bounce: 0.5));
        final ur = _seg(ms, 1580, 2130, const SpringOut(bounce: 0.5));
        final exit = _seg(ms, 2600, 3060, Curves.easeInOutQuad);
        return DelightLayer(alignment: Alignment.center, children: [
          Box(w: 140, h: 150, center: true, opacity: 1 - exit, scale: 1 - 0.1 * exit, origin: Alignment.bottomCenter, children: [
            // the seed (drawn behind the soil so it can sink in)
            Box(
              bottom: 21,
              w: 16,
              h: 22,
              color: _seedBrown,
              bw: 2.5,
              r: 8,
              origin: Alignment.bottomCenter,
              dy: -90 * (1 - fall) + 22 * sinkIn,
              opacity: 1 - _seg(ms, 900, 1000),
              deg: 20 * _wob(ms, 470, decay: 130, hz: 4),
              scaleX: ssx,
              scaleY: ssy,
            ),
            // the sprout, growing from under the soil line
            Box(
              bottom: 16,
              w: 8,
              h: 78,
              color: Pal.leaf,
              bw: 2,
              r: 4,
              center: true,
              origin: Alignment.bottomCenter,
              scaleY: grow,
              deg: hook + sway,
              opacity: grow > 0.01 ? 1 : 0,
              children: [
                _leaf(left: true, u: ul, flutter: 5 * _wave(s, 1.1) * idle),
                _leaf(left: false, u: ur, flutter: 5 * _wave(s, 1.1, -0.9) * idle),
              ],
            ),
            const Box(
              bottom: 0,
              w: 130,
              h: 24,
              color: _soil,
              bw: 2.5,
              radius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            Box(
              bottom: 20,
              w: 34,
              h: 14,
              color: _soil,
              bw: 2.5,
              radius: const BorderRadius.vertical(top: Radius.circular(12)),
              origin: Alignment.bottomCenter,
              dx: shake,
              scaleY: mound,
              opacity: mound > 0.02 ? 1 : 0,
            ),
            _crumbs(s - 0.47, 70, 128, seed: 5, count: 5, spread: 55),
            _crumbs(s - 1.17, 70, 124, seed: 9, count: 6, spread: 70),
          ]),
        ]);
      });
}

// ---- HoneyDrip: a drop swells on the dipper, stretches, lets go, falls and
// splashes into the jar ----------------------------------------------------
const _honey = Color(0xFFF0A92B);
const _honeyDk = Color(0xFFD68A13);

class HoneyDrip extends StatefulWidget {
  const HoneyDrip({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<HoneyDrip> createState() => _HoneyDripState();
}

class _HoneyDripState extends State<HoneyDrip> with TickerProviderStateMixin, DelightScene {
  static const _total = 2940;
  static const _dropTop = 62.0;
  static const _fallDist = 60.0;
  late final Timeline t;

  @override
  void initState() {
    super.initState();
    t = clock(_total, widget.onDone);
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final ms = t.raw * _total, s = ms / 1000;
        final e = _seg(ms, 0, 420, const BackOut(1.5));
        final exit = _seg(ms, 2500, 2940, Curves.easeInOutQuad);
        // Drop 1: swell, sag and stretch (anticipation), let go at 1250, fall.
        final landed = ms >= 1600;
        final swell = landed ? 0.75 * _seg(ms, 1850, 2450, Curves.easeOutCubic) : _seg(ms, 450, 1050, Curves.easeOutCubic);
        final fall = _seg(ms, 1250, 1600, Curves.easeInQuad);
        final dv = landed
            ? seq(ms, const [(1850, 0), (2450, -0.3)])
            : seq(ms, const [(950, 0), (1250, -1.5), (1320, -0.4), (1450, -0.8), (1600, -1.0)]);
        final (dsx, dsy) = squash(dv, amount: 0.25);
        final dropDy = landed ? 0.0 : fall * _fallDist;
        // A honey strand stays attached for a moment, then snaps back up.
        final strand = ms > 1250 && ms < 1480 ? (dropDy + 6) * (1 - _seg(ms, 1290, 1480, Curves.easeOutCubic)) : 0.0;
        // Dipper recoils up when the drop lets go, then bobs.
        final dipDy = -4 * _wob(ms, 1250, decay: 180, hz: 3.5) + 1.5 * _wave(s, 1.6);
        // Jar squashes when the drop lands.
        final jv = seq(ms, const [(1590, 0), (1650, 0.9), (1750, -0.35), (1850, 0.12), (1940, 0)]);
        final (jsx, jsy) = squash(jv, amount: 0.12);
        return DelightLayer(alignment: Alignment.center, children: [
          Box(
            w: 150,
            h: 180,
            center: true,
            opacity: math.min(1, e * 1.6) * (1 - exit),
            scale: (0.7 + 0.3 * e) * (1 - 0.08 * exit),
            children: [
              // strand, then the drop (both behind the dipper and the jar)
              Box(top: _dropTop - 2, w: 4, h: math.max(0, strand), color: _honey, opacity: strand > 0.5 ? 1 : 0),
              Box(
                top: _dropTop,
                w: 16,
                h: 22,
                color: _honey,
                bw: 2.5,
                r: 9,
                origin: Alignment.topCenter,
                dy: dropDy,
                scaleX: swell * dsx,
                scaleY: swell * dsy,
                opacity: swell > 0.03 ? 1 : 0,
              ),
              // dipper
              Box(top: 0, w: 8, h: 44, color: _seedBrown, bw: 2, r: 4, dy: dipDy),
              Box(top: 38, w: 36, h: 28, color: _honey, bw: 2.5, r: 9, dy: dipDy, children: const [
                Box(top: 8, left: 2, w: 30, h: 2, color: _honeyDk),
                Box(top: 16, left: 2, w: 30, h: 2, color: _honeyDk),
              ]),
              // the jar
              Box(bottom: 0, w: 64, h: 56, color: _honeyDk, bw: 3, r: 12, center: true, origin: Alignment.bottomCenter, scaleX: jsx, scaleY: jsy, children: const [
                Box(top: -8, w: 42, h: 12, color: Pal.paper, bw: 2.5, r: 5),
                Box(top: 16, left: 9, w: 8, h: 24, r: 4, color: Color(0x40FFFFFF)),
              ]),
              // splash out of the jar mouth
              Particles(
                t: s - 1.6,
                x: 75,
                y: 118,
                count: 7,
                every: 0.006,
                until: 0.04,
                life: 0.55,
                vx: (-80, 80),
                vy: (-170, -90),
                gravity: 650,
                seed: 4,
                style: const ParticleStyle(color: _honey, size: 6.5, grow: -0.3, border: Pal.ink),
              ),
            ],
          ),
        ]);
      });
}

// ---- SunflowerGrow (hero): the soil heaves, a shoot pushes up on an S-curve
// stem, leaves unfurl in turn, the bud turns to face you, petals fan out one by
// one, it blinks, breathes and sheds a little pollen --------------------------
const _sunPetal = Color(0xFFF4C430);
const _sunPetalBack = Color(0xFFE39A1E);
const _sunCenter = Color(0xFF7A4A28);
const _sunSeed = Color(0xFF5A3419);
const _sunLeaf = Color(0xFF5FB83D);
const _sunW = 180.0, _sunH = 236.0;
const _sunBase = Offset(90, 214); // stem foot, just under the soil line
const _sunStemLen = 128.0;

class SunflowerGrow extends StatefulWidget {
  const SunflowerGrow({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<SunflowerGrow> createState() => _SunflowerGrowState();
}

class _SunflowerGrowState extends State<SunflowerGrow> with TickerProviderStateMixin, DelightScene {
  static const _total = 3300;
  late final Timeline t;

  @override
  void initState() {
    super.initState();
    t = clock(_total, widget.onDone);
  }

  Widget _leaf(Offset p, double lean, {required bool left, required double u, required double flutter}) {
    const w = 40.0, h = 21.0;
    // Folded up along the stem, then springs open and settles.
    final deg = (left ? _lerp(80, 22, u) : _lerp(-80, -22, u)) + lean + flutter;
    return Box(
      left: left ? p.dx - w : p.dx,
      top: p.dy - h,
      w: w,
      h: h,
      color: _sunLeaf,
      bw: 2.2,
      radius: left
          ? const BorderRadius.only(topLeft: Radius.circular(21), bottomRight: Radius.circular(21), topRight: Radius.circular(4), bottomLeft: Radius.circular(4))
          : const BorderRadius.only(topRight: Radius.circular(21), bottomLeft: Radius.circular(21), topLeft: Radius.circular(4), bottomRight: Radius.circular(4)),
      origin: left ? Alignment.bottomRight : Alignment.bottomLeft,
      deg: deg,
      scale: 0.2 + 0.8 * u,
      opacity: (u * 5).clamp(0.0, 1.0),
      children: [
        // midrib
        Box(left: 6, top: h / 2 - 0.8, w: w - 12, h: 1.6, color: Pal.ink, opacity: 0.4, deg: left ? 14 : -14),
      ],
    );
  }

  Widget _petal(int i, double u, {required bool back}) => Box(
        w: 112,
        h: 112,
        deg: i * 30.0 + (back ? 15 : 0),
        center: true,
        children: [
          Box(
            top: back ? 2 : 6,
            w: back ? 17 : 18,
            h: back ? 34 : 33,
            color: back ? _sunPetalBack : _sunPetal,
            bw: 2,
            radius: const BorderRadius.vertical(top: Radius.circular(10), bottom: Radius.circular(4)),
            origin: Alignment.bottomCenter,
            scale: math.max(0, u),
            opacity: u > 0.01 ? 1 : 0,
          ),
        ],
      );

  @override
  Widget build(BuildContext context) => animate((_) {
        final ms = t.raw * _total, s = ms / 1000;
        // 1. Soil heaves and trembles (anticipation), then the shoot breaks out.
        final mound = seq(ms, const [(60, 0), (280, 1), (360, 1.3), (560, 0.5)]);
        final shake = ms > 100 && ms < 360 ? math.sin(ms * 0.12) * 1.5 : 0.0;
        // 2. Stem grows on an S-curve that wiggles while growing, then sways.
        final grow = _seg(ms, 340, 1180, const BackOut(1.1));
        final len = _sunStemLen * grow;
        final idle = _seg(ms, 1300, 1900);
        final wiggle = 12 * _wave(s, 0.6) * (4 * grow * (1 - grow)).clamp(0.0, 1.0);
        final sway = 5 * _wave(s - 1.3, 2.2) * idle;
        final bend = wiggle + sway * 0.8;
        final tipX = _sunBase.dx + wiggle * 0.3 + sway;
        final p0 = _sunBase;
        final p1 = Offset(_sunBase.dx + bend, _sunBase.dy - len * 0.36);
        final p2 = Offset(tipX - bend * 0.9, _sunBase.dy - len * 0.72);
        final p3 = Offset(tipX, _sunBase.dy - len);
        Offset at(double u) {
          final a = 1 - u;
          return p0 * (a * a * a) + p1 * (3 * a * a * u) + p2 * (3 * a * u * u) + p3 * (u * u * u);
        }

        double leanAt(double u) {
          final a = 1 - u;
          final d = (p1 - p0) * (3 * a * a) + (p2 - p1) * (6 * a * u) + (p3 - p2) * (3 * u * u);
          return d.distance < 0.01 ? 0 : math.atan2(d.dx, -d.dy) * 180 / math.pi;
        }

        // 3. Leaves unfurl one after the other, with spring follow-through.
        final ul = _seg(ms, 760, 1320, const SpringOut(bounce: 0.5, cycles: 1.8));
        final ur = _seg(ms, 920, 1480, const SpringOut(bounce: 0.5, cycles: 1.8));
        // 4. Head: a bud that rises, swells, turns to face you (fake 3D).
        final bud = seq(ms, const [(380, 0), (620, 0.38), (950, 0.5), (1250, 1)]);
        final turn = _seg(ms, 1120, 1560, const SpringOut(bounce: 0.4, cycles: 1.4));
        final disc = _seg(ms, 1080, 1440, const SpringOut(bounce: 0.5, cycles: 1.6));
        final breathe = 1 + 0.03 * _wave(s - 2.0, 1.3) * _seg(ms, 2000, 2250);
        final headDeg = _lerp(-32, 0, turn) + leanAt(1) * 0.6 + 2.5 * _wave(s - 1.3, 2.2, -0.8) * idle;
        final face = _seg(ms, 1450, 1650);
        final blink = 1 - 0.9 * seq(ms, const [(2350, 0), (2410, 1), (2480, 0)]);
        // 6. Exit: a small nod, then fade and settle down.
        final exit = _seg(ms, 2850, 3300, Curves.easeInOutQuad);
        final head = p3;
        return DelightLayer(alignment: Alignment.center, children: [
          Box(w: _sunW, h: _sunH, origin: Alignment.bottomCenter, opacity: _seg(ms, 0, 160) * (1 - exit), scale: 1 - 0.08 * exit, children: [
            if (len > 1) Positioned.fill(child: CustomPaint(painter: _StemPainter(p0, p1, p2, p3))),
            _leaf(at(0.3), leanAt(0.3), left: true, u: ul, flutter: 5 * _wave(s - 1.3, 2.2, -1.4) * idle),
            _leaf(at(0.47), leanAt(0.47), left: false, u: ur, flutter: 5 * _wave(s - 1.3, 2.2, -1.9) * idle),
            // flower head
            Box(
              left: head.dx - 56,
              top: head.dy - 56 - 8 * exit,
              w: 112,
              h: 112,
              center: true,
              deg: headDeg + 10 * exit,
              scaleX: _lerp(0.5, 1, turn) * breathe,
              scaleY: breathe,
              children: [
                // green calyx: the closed bud, later the back of the flower
                Box(w: 60, h: 60, r: 30, color: _sunLeaf, bw: 2.5, scale: bud),
                for (var i = 0; i < 12; i++) _petal(i, _seg(ms, 1380 + i * 40, 1800 + i * 40, const SpringOut(bounce: 0.5, cycles: 1.7)), back: true),
                for (var i = 0; i < 12; i++) _petal(i, _seg(ms, 1120 + i * 50, 1560 + i * 50, const SpringOut(bounce: 0.55, cycles: 1.8)), back: false),
                Box(w: 52, h: 52, r: 26, color: _sunCenter, bw: 3, scale: disc, children: [
                  for (final (x, y) in const [(9.0, 13.0), (37.0, 11.0), (7.0, 30.0), (39.0, 30.0), (23.0, 5.0)])
                    Box(left: x - 1.5, top: y - 1.5, w: 3, h: 3, r: 2, color: _sunSeed),
                  Box(left: 14, top: 18, w: 6, h: 6, r: 3, color: Pal.paper, opacity: face, scaleY: blink),
                  Box(left: 26, top: 18, w: 6, h: 6, r: 3, color: Pal.paper, opacity: face, scaleY: blink),
                  Box(left: 16, top: 27, w: 14, h: 8, opacity: face, children: [
                    Positioned.fill(child: CustomPaint(painter: _SmilePainter())),
                  ]),
                ]),
              ],
            ),
            // soil in front of the stem foot, with the heaving mound
            const Box(
              bottom: 0,
              left: 25,
              w: 130,
              h: 24,
              color: _soil,
              bw: 2.5,
              radius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            Box(
              bottom: 20,
              left: _sunBase.dx - 20,
              w: 40,
              h: 15,
              color: _soil,
              bw: 2.5,
              radius: const BorderRadius.vertical(top: Radius.circular(14)),
              origin: Alignment.bottomCenter,
              dx: shake,
              scaleY: mound,
              opacity: mound > 0.02 ? 1 : 0,
            ),
            _crumbs(s - 0.36, _sunBase.dx, _sunH - 30, seed: 17, count: 7, spread: 80),
            // pollen drifting up off the open flower
            Particles(
              t: s - 1.85,
              x: head.dx,
              y: head.dy - 6,
              count: 12,
              every: 0.09,
              until: 1.0,
              life: 1.1,
              vx: (-34, 34),
              vy: (-70, -30),
              gravity: -10,
              seed: 31,
              style: const ParticleStyle(color: _sunPetal, size: 5, grow: 0.2, border: Color(0xFFB9800F)),
            ),
          ]),
        ]);
      });
}

/// The sunflower stem: a cubic S-curve, ink outline under a green stroke.
class _StemPainter extends CustomPainter {
  _StemPainter(this.p0, this.p1, this.p2, this.p3);
  final Offset p0, p1, p2, p3;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(p0.dx, p0.dy)
      ..cubicTo(p1.dx, p1.dy, p2.dx, p2.dy, p3.dx, p3.dy);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, paint..color = Pal.ink..strokeWidth = 11);
    canvas.drawPath(path, paint..color = _sunLeaf..strokeWidth = 6.5);
  }

  @override
  bool shouldRepaint(_StemPainter old) => old.p0 != p0 || old.p1 != p1 || old.p2 != p2 || old.p3 != p3;
}

/// A little paper-coloured smile arc for the sunflower face.
class _SmilePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawArc(
      Rect.fromLTWH(0, -size.height, size.width, size.height * 2),
      math.pi * 0.15,
      math.pi * 0.7,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..color = Pal.paper,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---- LeafBurst ------------------------------------------------------------------
// A gust of wind sweeps a handful of big hand-drawn leaves across the screen.
// The wind streaks lead, the leaves follow a beat later, tumbling in fake 3D
// (scaleX = cos) and fluttering up and down at their own speeds.
const _leafStem = Color(0xFF6B4A2A);
const _leafColors = [
  Color(0xFF5FB83D),
  Color(0xFF3F9A57),
  Color(0xFF7AC74F),
  Color(0xFFE0A92E),
  Color(0xFFE8732B),
  Color(0xFFC4571F),
];
const _nLeaves = 9;
const _nGusts = 5;

class LeafBurst extends StatefulWidget {
  const LeafBurst({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<LeafBurst> createState() => _LeafBurstState();
}

class _LeafBurstState extends State<LeafBurst> with TickerProviderStateMixin, DelightScene {
  static const _total = 2200;
  late final Timeline t;

  @override
  void initState() {
    super.initState();
    t = clock(_total, widget.onDone);
  }

  // A wind streak line that whooshes across to show the gust.
  Widget _gust(int i, double ms, double sw, double sh) {
    final g = _seg(ms, (i % 3) * 150.0, (i % 3) * 150.0 + 800 + (i % 3) * 140, Curves.easeOutQuad);
    if (g <= 0 || g >= 1) return const SizedBox.shrink();
    final y = sh * (0.18 + ((i * 0.17) % 0.62));
    final len = 46.0 + (i % 3) * 26;
    final x = interp(g, const [0, 1], [-140, sw + 140]);
    final fade = g < 0.18 ? g / 0.18 : (g > 0.7 ? (1 - g) / 0.3 : 1.0);
    return Box(
      left: 0,
      top: 0,
      w: len,
      h: 13,
      opacity: fade * 0.45,
      dx: x,
      dy: y + math.sin(g * math.pi * 2 + i) * 9,
      scaleX: 0.7 + 0.6 * math.sin(g * math.pi), // stretches mid-whoosh
      children: [
        Box(left: 0, top: 0, w: len, h: 3, r: 2, color: const Color(0xE66E806E)),
        Box(left: 10, top: 10, w: len * 0.55, h: 3, r: 2, color: const Color(0xB36E806E), deg: -6),
      ],
    );
  }

  Widget _leaf(int i, double ms, double sw, double sh) {
    final start = 120.0 + (i % 4) * 90; // leaves follow the gust a beat later
    final dur = 1400.0 + (i % 4) * 120;
    final u = _seg(ms, start, start + dur);
    if (u <= 0 || u >= 1) return const SizedBox.shrink();
    final size = 28.0 + (i % 3) * 11; // 28 to 50; bigger ones read as closer
    final dir = i.isEven ? 1 : -1;
    // Ease in on the gust, cruise, coast out; flutter makes the speed uneven.
    final travel = Curves.easeInOutSine.transform(u);
    final x = interp(travel, const [0, 1], [-80, sw + 80]) + 16 * math.sin(u * math.pi * 4 + i);
    final startY = sh * (0.16 + ((i * 0.13) % 0.6));
    final rise = -40.0 - (i % 3) * 34; // lifted on the gust, then sinking a little
    final y = startY + rise * seq(u, const [(0, 0), (0.6, 1), (1, 0.75)]) + math.sin(u * math.pi * 3 + i) * 20;
    final rot = dir * (u * 320 + math.sin(u * 9 + i) * 38);
    // Tumbling in depth: the blade flips edge-on and over.
    var flip = math.cos(u * math.pi * (2 + i % 3) + i);
    if (flip.abs() < 0.08) flip = flip.isNegative ? -0.08 : 0.08;
    final tilt = 0.85 + 0.15 * math.sin(u * math.pi * 3 + i * 2);
    final fade = u < 0.08 ? u / 0.08 : (u > 0.86 ? (1 - u) / 0.14 : 1.0);
    return Box(
      left: 0,
      top: 0,
      w: size,
      h: size * 0.74 + 6,
      opacity: fade,
      dx: x,
      dy: y,
      deg: rot,
      scaleX: flip,
      scaleY: tilt,
      children: [_drawnLeaf(size, _leafColors[i % _leafColors.length])],
    );
  }

  @override
  Widget build(BuildContext context) {
    final sw = screenW(context), sh = screenH(context);
    return animate((_) {
      final ms = t.raw * _total;
      return DelightLayer(children: [
        for (var i = 0; i < _nGusts; i++) _gust(i, ms, sw, sh),
        for (var i = 0; i < _nLeaves; i++) _leaf(i, ms, sw, sh),
      ]);
    });
  }
}

// A hand-drawn leaf: blade pointed at two corners, a midrib and side veins, a stem.
Widget _drawnLeaf(double size, Color color) {
  final w = size, h = size * 0.74;
  final midLen = math.sqrt(w * w + h * h) * 0.82;
  // RN scales oversized radii down to fit (CSS rule); do it explicitly.
  final big = w * 0.95, small = w * 0.16;
  final f = math.min(1.0, math.min(w / (big + small), h / (big + small)));
  return Box(left: 0, top: 0, w: w, h: h + 6, children: [
    // stem at the lower-left point
    const Box(left: 0, bottom: 0, w: 2.5, h: 9, color: _leafStem, r: 2, deg: 32),
    // blade: round the TL + BR corners so it points at TR + BL
    Box(
      left: 0,
      top: 0,
      w: w,
      h: h,
      color: color,
      bw: 2,
      radius: BorderRadius.only(
        topLeft: Radius.circular(big * f),
        bottomRight: Radius.circular(big * f),
        topRight: Radius.circular(small * f),
        bottomLeft: Radius.circular(small * f),
      ),
    ),
    // midrib runs corner to corner
    Box(
      left: (w - midLen) / 2,
      top: h / 2 - 0.75,
      w: midLen,
      h: 1.5,
      color: Pal.ink,
      opacity: 0.5,
      deg: -math.atan2(h, w) * 180 / math.pi,
    ),
    // a couple of side veins
    Box(left: w * 0.32, top: h * 0.4, w: w * 0.26, h: 1.2, color: Pal.ink, opacity: 0.4, origin: Alignment.centerLeft, deg: -66),
    Box(left: w * 0.5, top: h * 0.5, w: w * 0.26, h: 1.2, color: Pal.ink, opacity: 0.4, origin: Alignment.centerLeft, deg: -8),
  ]);
}

// ---- GrowingPlant (components/GrowingPlant.tsx) --------------------------------
// A potted sunflower: the pot pops in, the stem pushes up through the soil,
// leaves spring open, petals pop one by one around the core, and the head
// bobs a beat behind the stem's sway.
const _gpStem = Color(0xFF3F9A57);
const _gpLeaf = Color(0xFF4FAF5B);
const _gpPetal = Color(0xFFF3B829);
const _gpPetalD = Color(0xFFE09A16);
const _gpCore = Color(0xFF5A3A1C);
const _gpPot = Color(0xFFC87F4A);
const _gpPotRim = Color(0xFFD8915A);
const _gpBase = 70.0; // horizontal centre (container is 140 wide)
const _gpPetals = 12;
const _gpFlowerBottom = 98.0; // flower-head centre, from container bottom

class GrowingPlant extends StatefulWidget {
  const GrowingPlant({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<GrowingPlant> createState() => _GrowingPlantState();
}

class _GrowingPlantState extends State<GrowingPlant> with TickerProviderStateMixin, DelightScene {
  static const _total = 2420;
  late final Timeline t;

  @override
  void initState() {
    super.initState();
    t = clock(_total, widget.onDone);
  }

  Widget _petal(int i, double ms, double hx, double hy) {
    final angleDeg = i * (360 / _gpPetals);
    final a = rad(angleDeg);
    final u = _seg(ms, 1000 + i * 45, 1380 + i * 45, const SpringOut(bounce: 0.55, cycles: 1.7));
    final r = 20 * u;
    return Box(
      bottom: _gpFlowerBottom - 13,
      left: _gpBase - 6,
      w: 12,
      h: 26,
      r: 6,
      color: i.isEven ? _gpPetal : _gpPetalD,
      bw: 1.5,
      opacity: u > 0.01 ? 1 : 0,
      dx: math.cos(a) * r + hx,
      dy: -math.sin(a) * r + hy,
      deg: -angleDeg + 90,
      scale: math.max(0, u),
    );
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final ms = t.raw * _total, s = ms / 1000;
        // Pot pops in with a squash.
        final pv = seq(ms, const [(0, -0.6), (140, 0.8), (260, -0.25), (360, 0)]);
        final (psx, psy) = squash(pv, amount: 0.15);
        final stemH = (_gpFlowerBottom - 38) * _seg(ms, 180, 1000, Curves.easeOutCubic);
        final sl = _seg(ms, 520, 1020, const SpringOut(bounce: 0.35, cycles: 1.3));
        final sr = _seg(ms, 640, 1140, const SpringOut(bounce: 0.35, cycles: 1.3));
        final sc = _seg(ms, 900, 1260, const SpringOut(bounce: 0.5, cycles: 1.6));
        // Sway once it has bloomed; the head lags the stem (overlap) and breathes.
        final idle = _seg(ms, 1100, 1500);
        final sway = 2.5 * _wave(s, 1.9) * idle;
        final hx = 2.5 * _wave(s, 1.9, -0.8) * idle;
        final hy = 1.2 * _wave(s, 0.95) * idle;
        final opacity = _seg(ms, 0, 200) * (1 - _seg(ms, 1900, 2420, Curves.easeInOutQuad));
        return DelightLayer(alignment: Alignment.center, children: [
          Box(w: 140, h: 170, opacity: opacity, children: [
            Box(left: 0, top: 0, w: 140, h: 170, origin: Alignment.bottomCenter, deg: sway, children: [
              // stem
              Box(bottom: 38, left: _gpBase - 3, w: 6, h: math.max(4, stemH), color: _gpStem, bw: 2, r: 4, opacity: stemH > 1 ? 1 : 0),
              // two leaves that angle up + out from the base, springing open
              Box(bottom: 52, left: _gpBase - 8, w: 16, h: 24, r: 8, color: _gpLeaf, bw: 2, origin: Alignment.bottomCenter, opacity: sl > 0.01 ? 1 : 0, scale: math.max(0, sl), deg: -42 - 4 * _wave(s, 1.9, -1.2) * idle),
              Box(bottom: 52, left: _gpBase - 8, w: 16, h: 24, r: 8, color: _gpLeaf, bw: 2, origin: Alignment.bottomCenter, opacity: sr > 0.01 ? 1 : 0, scale: math.max(0, sr), deg: 42 - 4 * _wave(s, 1.9, -1.5) * idle),
              for (var i = 0; i < _gpPetals; i++) _petal(i, ms, hx, hy),
              Box(bottom: _gpFlowerBottom - 15, left: _gpBase - 15, w: 30, h: 30, r: 15, color: _gpCore, bw: 2.5, opacity: sc > 0.01 ? 1 : 0, scale: math.max(0, sc), dx: hx, dy: hy),
            ]),
            // terracotta pot with a soil top
            Box(bottom: 0, left: _gpBase - 30, w: 60, h: 40, origin: Alignment.bottomCenter, scaleX: psx, scaleY: psy, children: const [
              Box(bottom: 0, left: 5, w: 50, h: 28, color: _gpPot, bw: 2.5, radius: BorderRadius.vertical(bottom: Radius.circular(12))),
              Box(bottom: 25, left: 0, w: 60, h: 12, color: _gpPotRim, bw: 2.5, r: 5),
            ]),
            _crumbs(s - 0.2, _gpBase, 170 - 38, seed: 13, count: 5, spread: 45),
          ]),
        ]);
      });
}

final List<DelightEntry> kGroupC = [
  DelightEntry('Pumpkin', ({onDone}) => Pumpkin(onDone: onDone), shotsAt: const [200, 410, 640, 1600, 2860]),
  DelightEntry('Mushrooms', ({onDone}) => Mushrooms(onDone: onDone), shotsAt: const [360, 460, 700, 1800, 2900]),
  DelightEntry('Wheat', ({onDone}) => Wheat(onDone: onDone), shotsAt: const [300, 900, 1400, 2000]),
  DelightEntry('SeedSprout', ({onDone}) => SeedSprout(onDone: onDone), shotsAt: const [300, 480, 1120, 1500, 2200]),
  DelightEntry('HoneyDrip', ({onDone}) => HoneyDrip(onDone: onDone), shotsAt: const [900, 1240, 1310, 1650, 2200]),
  DelightEntry('SunflowerGrow', ({onDone}) => SunflowerGrow(onDone: onDone), shotsAt: const [300, 700, 1100, 1300, 1600, 2400]),
  DelightEntry('LeafBurst', ({onDone}) => LeafBurst(onDone: onDone), shotsAt: const [400, 900, 1500]),
  DelightEntry('GrowingPlant', ({onDone}) => GrowingPlant(onDone: onDone), shotsAt: const [600, 1150, 1700]),
];
