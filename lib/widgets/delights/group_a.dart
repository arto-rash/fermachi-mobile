// Delights ported from components/Delights.tsx (group A): Butterfly,
// WateringCan, Drone, Windmill, RainCloud, Ladybug.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'kit.dart';
import 'pool.dart';

final List<DelightEntry> kGroupA = [
  DelightEntry('Butterfly', ({onDone}) => Butterfly(onDone: onDone), shotsAt: const [900, 1500, 2100]),
  DelightEntry('WateringCan', ({onDone}) => WateringCan(onDone: onDone), shotsAt: const [600, 1600, 2600]),
  DelightEntry('Drone', ({onDone}) => Drone(onDone: onDone), shotsAt: const [1200, 1700, 2300]),
  DelightEntry('Windmill', ({onDone}) => Windmill(onDone: onDone), shotsAt: const [300, 1400, 2500]),
  DelightEntry('RainCloud', ({onDone}) => RainCloud(onDone: onDone), shotsAt: const [600, 1800, 2900]),
  DelightEntry('Ladybug', ({onDone}) => Ladybug(onDone: onDone), shotsAt: const [900, 1820, 1950]),
];

/// RN `withRepeat(withSequence(withTiming(a), withTiming(b), ...), -1)`: steps
/// through [steps] (target, ms) forever, each leg eased by [curve] (the RN
/// withTiming default is inOut(quad)). A manual timeline is bounded to 0..1,
/// so ranges like -1..1 are stored as 0..1 and mapped by the caller.
void _cycle(State s, Timeline t, List<(double, int)> steps, {Curve curve = Curves.easeInOutQuad, int i = 0}) {
  final (to, ms) = steps[i % steps.length];
  t.to(to, ms, curve: curve).then((_) {
    if (s.mounted) _cycle(s, t, steps, curve: curve, i: i + 1);
  });
}

// ---- Butterfly (wings flap, wavy flight) -----------------------------------
const _bWing = Color(0xFFE8732B);
const _bWing2 = Color(0xFFF2B134);

class Butterfly extends StatefulWidget {
  const Butterfly({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Butterfly> createState() => _ButterflyState();
}

class _ButterflyState extends State<Butterfly> with TickerProviderStateMixin, DelightScene {
  late final flap = loop(230, curve: Curves.easeInOutQuad, reverse: true);
  late final p = once(3000, curve: Curves.easeInOutQuad, onDone: () => finish(widget.onDone));

  @override
  Widget build(BuildContext context) {
    final sw = screenW(context), sh = screenH(context);
    return animate((_) {
      final x = interp(p.value, const [0, 1], [-80, sw + 80]);
      final wave = math.sin(p.value * math.pi * 4);
      final sx = 0.45 + 0.55 * (1 - flap.value);
      return DelightLayer(children: [
        Box(left: 0, top: 0, w: 56, h: 48, center: true, dx: x, dy: sh * 0.46 + wave * 60, deg: wave * 10, children: [
          // left wings, hinged at the body
          Box(left: 0, top: 5, w: 24, h: 34, origin: Alignment.centerRight, scaleX: sx, children: const [
            Box(left: 0, top: 0, w: 24, h: 18, color: _bWing, bw: 2, radius: BorderRadius.only(topLeft: Radius.circular(14), bottomLeft: Radius.circular(10), topRight: Radius.circular(4), bottomRight: Radius.circular(4))),
            Box(left: 6, top: 20, w: 18, h: 14, color: _bWing2, bw: 2, radius: BorderRadius.only(bottomLeft: Radius.circular(12), topLeft: Radius.circular(4), topRight: Radius.circular(4), bottomRight: Radius.circular(4))),
          ]),
          // right wings
          Box(right: 0, top: 5, w: 24, h: 34, origin: Alignment.centerLeft, scaleX: sx, children: const [
            Box(left: 0, top: 0, w: 24, h: 18, color: _bWing, bw: 2, radius: BorderRadius.only(topRight: Radius.circular(14), bottomRight: Radius.circular(10), topLeft: Radius.circular(4), bottomLeft: Radius.circular(4))),
            Box(left: 0, top: 20, w: 18, h: 14, color: _bWing2, bw: 2, radius: BorderRadius.only(bottomRight: Radius.circular(12), topRight: Radius.circular(4), topLeft: Radius.circular(4), bottomLeft: Radius.circular(4))),
          ]),
          // body
          const Box(w: 6, h: 30, r: 3, color: Color(0xFF23221F), bw: 1.5),
          // antennae
          const Box(top: 1, left: 25, w: 1.5, h: 9, color: Pal.ink, deg: -22),
          const Box(top: 1, left: 30, w: 1.5, h: 9, color: Pal.ink, deg: 22),
        ]),
      ]);
    });
  }
}

// ---- Watering can: tilts, pours an arcing stream, a sprout drinks it in ----
const _can = Color(0xFF3A945A);
const _canDk = Color(0xFF2F7D4B);
const _water = Color(0xFF7FD0F0);
const _waterDk = Color(0xFF2C7FA3);
const _soil = Color(0xFF7A4A28);
const _soilDk = Color(0xFF5F3A20);
const _sprout = Color(0xFF3F9A57);

// Stream geometry inside the 220x190 scene (bottom/left origin). The rose pours
// from NX,NY and the water lands on the sprout at LX,LY.
const double _nx = 100, _ny = 120, _lx = 132, _ly = 32;

class WateringCan extends StatefulWidget {
  const WateringCan({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<WateringCan> createState() => _WateringCanState();
}

class _WateringCanState extends State<WateringCan> with TickerProviderStateMixin, DelightScene {
  late final Timeline enter, tilt, flow, grow, sway01, exit;

  @override
  void initState() {
    super.initState();
    enter = once(480, curve: const BackOut(1.2)); // can dips into frame
    tilt = manual(); // pour rhythm
    _cycle(this, tilt, const [(1, 680), (0.72, 460)]);
    flow = loop(600); // stream + splash cycle
    sway01 = manual(initial: 0.5); // sprout sway, -1..1 stored as 0..1
    _cycle(this, sway01, const [(1, 760), (0, 760)]);
    grow = once(2000, curve: Curves.easeOutCubic, delay: 280); // sprout drinks and grows
    exit = once(520, curve: Curves.easeInQuad, delay: 2900, onDone: () => finish(widget.onDone)); // lift away + fade
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final e = math.min(1.0, enter.value);
        final ex = exit.value;
        final f = flow.value;
        return DelightLayer(alignment: Alignment.center, children: [
          Box(w: 220, h: 190, opacity: math.min(1, enter.value * 1.4) * (1 - ex), children: [
            // soil mound
            const Box(bottom: 0, left: 44, w: 132, h: 30, color: _soil, bw: 2.5, radius: BorderRadius.vertical(top: Radius.circular(22))),
            const Box(bottom: 17, left: 62, w: 96, h: 7, color: _soilDk, r: 4, opacity: 0.55),

            // the seedling that drinks the water in
            _seedling(grow.value, sway01.value * 2 - 1, left: _lx - 23, bottom: 22),

            // splash where the stream lands
            for (var i = 0; i < 4; i++) _splash(i, f),

            // arcing water stream from the rose
            for (var i = 0; i < 8; i++) _streamDrop(i, f),

            // the watering can. Group pivots about the rose so it reads as a pour.
            Box(
              left: 8,
              bottom: 58,
              w: 104,
              h: 110,
              origin: const Alignment(0.68, -0.52), // RN transformOrigin 84% 24%
              dx: (1 - e) * -34,
              dy: (1 - e) * -30 - ex * 30,
              deg: -8 - tilt.value * 21,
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

  Widget _streamDrop(int i, double flow) {
    final t = (flow + i / 8) % 1;
    final x = _nx + (_lx - _nx) * t;
    final y = _ny - (_ny - _ly) * t * t; // accelerating fall
    final fade = t > 0.9 ? (1 - t) / 0.1 : 1.0;
    return Box(left: -3, bottom: 0, w: 6, h: 9, r: 3, color: _water, bw: 1.2, bc: _waterDk, opacity: fade, dx: x, dy: -y, scaleY: 1 + t * 1.4);
  }

  Widget _splash(int i, double flow) {
    final t = (flow + i * 0.25) % 1;
    final hop = math.sin(t * math.pi) * 11;
    final out = (i - 1.5) * 7 * t;
    return Box(left: -2.5, bottom: 0, w: 5, h: 5, r: 3, color: _water, bw: 1, bc: _waterDk, opacity: (1 - t) * 0.9, dx: _lx + out, dy: -(_ly + hop), scale: 0.5 + t * 0.4);
  }
}

// A little plant: stem grows, a lower pair then an upper pair of leaves unfurl,
// so the full-grown sprout reads as a complete plant (not two bare leaves).
const double _seedStem = 46;

Widget _seedling(double grow, double sway, {required double left, required double bottom}) {
  double s(double a, double b) => interp(grow, [a, b], const [0, 1], clamp: true);
  final lLow = s(0.26, 0.56), rLow = s(0.34, 0.64), lTop = s(0.54, 0.84), rTop = s(0.66, 0.96);
  return Box(
    bottom: bottom,
    left: left,
    w: 56,
    h: _seedStem + 28,
    origin: Alignment.bottomCenter,
    deg: sway * 5 * math.min(1, grow * 1.6),
    children: [
      // stem (RN alignItems center)
      Box(bottom: 0, left: 25.5, w: 5, h: interp(grow, const [0, 1], const [2, _seedStem], clamp: true), color: _sprout, bw: 2, r: 3),
      // lower pair of leaves, a little smaller
      Box(bottom: 0, left: 0, w: 56, h: 18, dy: -interp(grow, const [0, 1], const [2, _seedStem * 0.46], clamp: true), children: [
        _seedLeaf(right: 27, origin: Alignment.bottomRight, s: lLow, deg: -52, flip: true, small: true),
        _seedLeaf(left: 27, origin: Alignment.bottomLeft, s: rLow, deg: 52, small: true),
      ]),
      // upper pair at the tip, the main V
      Box(bottom: 0, left: 0, w: 56, h: 20, dy: -interp(grow, const [0, 1], const [2, _seedStem], clamp: true), children: [
        _seedLeaf(right: 27, origin: Alignment.bottomRight, s: lTop, deg: -36, flip: true),
        _seedLeaf(left: 27, origin: Alignment.bottomLeft, s: rTop, deg: 36),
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

// ---- Crop-spraying drone: rotors blur, banks across, mists the field -------
const _drone = Color(0xFF46566B);
const _droneDk = Color(0xFF2F3A4F);
const _mist = Color(0xFFBFE7D2);

class Drone extends StatefulWidget {
  const Drone({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Drone> createState() => _DroneState();
}

class _DroneState extends State<Drone> with TickerProviderStateMixin, DelightScene {
  late final rotor = loop(120); // blade spin
  late final mist = loop(880); // spray cycle
  late final p = once(3400, curve: Curves.easeInOutQuad, onDone: () => finish(widget.onDone)); // flight across

  Widget _rotor(double left, double top) => Box(left: left, top: top, w: 40, h: 40, center: true, children: [
        const Box(w: 40, h: 12, r: 6, color: Color(0x38788CA0), bw: 1, bc: Color(0x382B2A26)),
        Box(w: 40, h: 40, center: true, deg: rotor.value * 360, children: const [
          Box(w: 40, h: 4, r: 2, color: _droneDk, bw: 1),
          Box(w: 4, h: 40, r: 2, color: _droneDk, bw: 1),
        ]),
        const Box(w: 9, h: 9, r: 5, color: Pal.gold, bw: 1.5),
      ]);

  Widget _mistDrop(int i) {
    final col = i.isEven ? 60.0 : 86.0;
    final spread = ((i * 53) % 16) - 8.0;
    final t = (mist.value + i / 12) % 1;
    return Box(left: col, top: 70, w: 5, h: 5, r: 3, color: _mist, opacity: (1 - t) * 0.8, dx: spread * t, dy: t * 50, scale: 0.5 + t * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    final sw = screenW(context), sh = screenH(context);
    return animate((_) {
      final x = interp(p.value, const [0, 1], [-150, sw + 150]);
      final wave = math.sin(p.value * math.pi * 3);
      return DelightLayer(children: [
        Box(left: 0, top: 0, w: 150, h: 100, dx: x, dy: sh * 0.34 + wave * 18, deg: wave * 5, children: [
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
          // spray tank under the body
          const Box(left: 58, top: 52, w: 34, h: 14, color: Color(0x737FD0F0), bw: 2, radius: BorderRadius.vertical(bottom: Radius.circular(8))),
          // landing skids
          const Box(left: 52, top: 64, w: 3, h: 14, color: Pal.ink, origin: Alignment.topCenter, deg: 13),
          const Box(left: 95, top: 64, w: 3, h: 14, color: Pal.ink, origin: Alignment.topCenter, deg: -13),
          const Box(left: 44, top: 78, w: 64, h: 4, color: Pal.ink, r: 2),
          // nozzles + spray mist
          const Box(left: 60, top: 64, w: 4, h: 6, color: Pal.ink),
          const Box(left: 86, top: 64, w: 4, h: 6, color: Pal.ink),
          for (var i = 0; i < 12; i++) _mistDrop(i),
        ]),
      ]);
    });
  }
}

// ---- Farm windmill: lattice tower, the fan spins, head sways into the wind ---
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
  // RN animates one `enter` value up then back to 0. A manual timeline clamps
  // the back-out overshoot, so the way in and the way out are two timelines.
  late final Timeline enterIn, enterOut, spin, sway01;

  @override
  void initState() {
    super.initState();
    enterIn = once(480, curve: const BackOut(1.3));
    spin = loop(2600);
    sway01 = manual(initial: 0.5);
    _cycle(this, sway01, const [(1, 1100), (0, 1100)]);
    enterOut = once(460, curve: Curves.easeInOutQuad, delay: 2700, onDone: () => finish(widget.onDone));
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final e = enterIn.value * (1 - enterOut.value);
        final sway = sway01.value * 2 - 1;
        return DelightLayer(alignment: Alignment.center, children: [
          Box(w: 170, h: 232, opacity: math.min(1, e * 1.3), scale: 0.7 + 0.3 * math.min(1, e), children: [
            // lattice tower
            Box(bottom: 0, left: 50, w: 70, h: 150, children: [
              const Box(bottom: 0, left: 4, w: 5, h: 150, color: _millWood, bw: 2, origin: Alignment.bottomCenter, deg: 7),
              const Box(bottom: 0, right: 4, w: 5, h: 150, color: _millWood, bw: 2, origin: Alignment.bottomCenter, deg: -7),
              for (final (i, b) in const [16.0, 58.0, 100.0].indexed)
                Box(bottom: b, left: 9 + i * 4.0, w: 52 - i * 8.0, h: 3, color: Pal.ink, deg: i.isOdd ? 7 : -7),
            ]),
            // head: tail vane + spinning fan, sways into the wind
            Box(bottom: 130, left: 35, w: 100, h: 100, center: true, origin: Alignment.bottomCenter, deg: sway * 2.5, children: [
              // tail boom + vane
              const Box(left: 50, top: 47, w: 34, h: 4, color: Pal.ink),
              const Box(left: 78, top: 38, w: 26, h: 22, color: _millBlade, bw: 2, r: 4),
              // fan of blades
              Box(w: 92, h: 92, center: true, deg: spin.value * 360, children: [
                for (var i = 0; i < _millN; i++)
                  Box(left: 0, top: 0, w: 92, h: 92, deg: i * (360 / _millN), children: const [
                    Box(left: 42.5, top: 2, w: 7, h: 33, color: _millBlade, bw: 1.5, r: 2, deg: 13),
                  ]),
                const Box(w: 15, h: 15, r: 8, color: Pal.gold, bw: 2.5),
              ]),
            ]),
          ]),
        ]);
      });
}

// ---- Rain cloud: drifts in, rains, a sprout perks up as it drinks ----------
const _cloud = Color(0xFFEEF1F5);
const _cloudDk = Color(0xFFD4DAE2);

class RainCloud extends StatefulWidget {
  const RainCloud({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<RainCloud> createState() => _RainCloudState();
}

class _RainCloudState extends State<RainCloud> with TickerProviderStateMixin, DelightScene {
  late final Timeline enter, drift01, rain, grow, exit;

  @override
  void initState() {
    super.initState();
    enter = once(520, curve: const BackOut(1.1));
    drift01 = manual(initial: 0.5); // -1..1 stored as 0..1
    _cycle(this, drift01, const [(1, 1300), (0, 1300)]);
    rain = loop(720);
    grow = once(2200, curve: Curves.easeOutCubic, delay: 420);
    exit = once(520, curve: Curves.easeInOutQuad, delay: 3000, onDone: () => finish(widget.onDone));
  }

  Widget _rainDrop(int i) {
    final x = 44.0 + (i % 6) * 20 + (i > 5 ? 10 : 0);
    final t = (rain.value + i / 11) % 1;
    final o = t < 0.12 ? t / 0.12 : (t > 0.9 ? (1 - t) / 0.1 : 0.95);
    return Box(top: 0, left: 0, w: 4, h: 12, r: 2, color: _water, bw: 1, bc: _waterDk, opacity: o, dx: x, dy: 70 + t * 96, scaleY: 1.4);
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final drift = drift01.value * 2 - 1;
        return DelightLayer(alignment: Alignment.center, children: [
          Box(w: 200, h: 210, opacity: math.min(1, enter.value * 1.4) * (1 - exit.value), children: [
            // seedling drinking the rain
            _seedling(grow.value, drift, left: 77, bottom: 6),

            // rain streaks falling from the cloud base
            for (var i = 0; i < 11; i++) _rainDrop(i),

            // the cloud
            Box(top: 6, left: 38, w: 124, h: 70, dx: drift * 8, dy: (1 - math.min(1, enter.value)) * -24, children: const [
              Box(left: 0, top: 26, w: 50, h: 44, r: 24, color: _cloud, bw: 3),
              Box(left: 30, top: 4, w: 60, h: 58, r: 30, color: _cloud, bw: 3),
              Box(left: 72, top: 22, w: 52, h: 46, r: 25, color: _cloud, bw: 3),
              // flat-ish underbelly to hide the inner outlines (RN borderTopWidth 0: clip the top edge off)
              Box(left: 8, top: 44, w: 108, h: 26, clip: true, children: [
                Box(left: 0, top: -3, w: 108, h: 29, color: _cloudDk, bw: 3, radius: BorderRadius.vertical(bottom: Radius.circular(20))),
              ]),
            ]),
          ]),
        ]);
      });
}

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
