// Delights ported from components/Delights.tsx (group B): Snail, Dragonfly,
// CarrotPull, Beehive, AppleWorm, Corn, Grapes.
//
// Note: a Reanimated `withTiming` with no easing uses Easing.inOut(Easing.quad),
// so those steps use Curves.easeInOutQuad here.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'kit.dart';
import 'pool.dart';

final List<DelightEntry> kGroupB = [
  DelightEntry('Snail', ({onDone}) => Snail(onDone: onDone), shotsAt: const [1200, 2000, 2700]),
  DelightEntry('Dragonfly', ({onDone}) => Dragonfly(onDone: onDone), shotsAt: const [900, 1600, 2300]),
  DelightEntry('CarrotPull', ({onDone}) => CarrotPull(onDone: onDone), shotsAt: const [300, 800, 1600]),
  DelightEntry('Beehive', ({onDone}) => Beehive(onDone: onDone), shotsAt: const [700, 1500, 2400]),
  DelightEntry('AppleWorm', ({onDone}) => AppleWorm(onDone: onDone), shotsAt: const [600, 1200, 2000]),
  DelightEntry('Corn', ({onDone}) => Corn(onDone: onDone), shotsAt: const [600, 1400, 2300]),
  DelightEntry('Grapes', ({onDone}) => Grapes(onDone: onDone), shotsAt: const [600, 1400, 2300]),
];

const _inOutQuad = Curves.easeInOutQuad;

/// Keyframe walk: [keys] are the values a Reanimated withSequence/withRepeat
/// passes through, one [step] ms apart, each step eased with [curve]. Past the
/// last key it holds the last value.
double _keys(double ms, List<double> keys, double step, {Curve curve = _inOutQuad}) {
  final i = (ms / step).floor();
  if (i >= keys.length - 1) return keys.last;
  if (i < 0) return keys.first;
  final t = curve.transform(((ms - i * step) / step).clamp(0.0, 1.0));
  return keys[i] + (keys[i + 1] - keys[i]) * t;
}

/// withRepeat(withSequence(to 1, to -1), -1, true) starting at 0: the reversed
/// passes run -1 → 1 → 0, so one full cycle is 0, 1, -1, 1, 0.
const _swayKeys = [0.0, 1.0, -1.0, 1.0, 0.0];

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

// ---- Snail: glides across with a spiral shell and bobbing eye-stalks --------
const _snailFoot = Color(0xFFD6A866);
const _snailFootDk = Color(0xFFBD8E4D);
const _snailShell = Color(0xFFCAA15A);
const _snailShellDk = Color(0xFFA9803F);

class Snail extends StatefulWidget {
  const Snail({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Snail> createState() => _SnailState();
}

class _SnailState extends State<Snail> with TickerProviderStateMixin, DelightScene {
  late final pulse = loop(520, curve: _inOutQuad, reverse: true); // foot inches + eye-stalk bob
  late final p = once(4400, curve: _inOutQuad, onDone: () => finish(widget.onDone)); // glide across

  @override
  Widget build(BuildContext context) {
    final sw = screenW(context), sh = screenH(context);
    return animate((_) {
      final x = interp(p.value, const [0, 1], [-100, sw + 100]);
      final pu = pulse.value;
      return DelightLayer(children: [
        Box(left: 0, top: 0, w: 78, h: 56, dx: x, dy: sh * 0.6 + math.sin(p.value * math.pi * 22) * 1.5, children: [
          // slime trail
          Box(left: -34, bottom: 2, w: 44, h: 3, r: 2, color: const Color(0xB396C8D2), opacity: 0.3 + pu * 0.15),
          // foot
          Box(left: 2, bottom: 2, w: 64, h: 16, origin: Alignment.centerLeft, scaleX: 1 + pu * 0.05, children: const [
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
          ]),
          // head rising at the front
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
          // eye-stalks
          Box(left: 58, bottom: 26, w: 4, h: 18, origin: Alignment.bottomCenter, deg: -2 + pu * 8, children: const [
            Box(bottom: 0, left: 1, w: 2.5, h: 16, color: _snailFoot, bw: 1),
            Box(top: 0, left: -1, w: 7, h: 7, r: 4, color: Pal.paper, bw: 1.5, children: [
              Box(top: 1.5, left: 2, w: 2.5, h: 2.5, r: 2, color: Pal.ink),
            ]),
          ]),
          Box(left: 50, bottom: 26, w: 4, h: 15, origin: Alignment.bottomCenter, deg: -12 + pu * 8, children: const [
            Box(bottom: 0, left: 1, w: 2.5, h: 13, color: _snailFoot, bw: 1),
            Box(top: 0, left: -1, w: 6, h: 6, r: 3, color: Pal.paper, bw: 1.5),
          ]),
          // spiral shell on the back
          const Box(left: 4, bottom: 8, w: 40, h: 40, r: 20, color: _snailShell, bw: 3, center: true, children: [
            Box(w: 28, h: 28, r: 14, bw: 2.5, bc: _snailShellDk),
            Box(w: 16, h: 16, r: 8, bw: 2.5),
            Box(w: 5, h: 5, r: 3, color: _snailShellDk),
          ]),
        ]),
      ]);
    });
  }
}

// ---- Dragonfly: darts and hovers, wings a blur -----------------------------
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
  late final flap = loop(70, curve: _inOutQuad, reverse: true); // fast wings
  late final p = once(3200, curve: Curves.easeInOutCubic, onDone: () => finish(widget.onDone)); // dart across

  Widget _wing(double deg, int phase) {
    final f = flap.value;
    return Box(
      left: 12,
      top: 22,
      w: 48,
      h: 9,
      origin: Alignment.centerRight,
      deg: deg,
      opacity: 0.45 + 0.45 * (phase == 1 ? f : 1 - f),
      children: const [
        Box(left: 0, top: 0, w: 48, h: 9, r: 5, color: _dwing, bw: 1.5, bc: Color(0x732B2A26)),
        Box(top: 4, left: 5, w: 38, h: 1, color: Color(0x4D2B2A26)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final sw = screenW(context), sh = screenH(context);
    return animate((_) {
      final v = p.value;
      final x = interp(v, const [0, 1], [-90, sw + 90]);
      final dart = math.sin(v * math.pi * 7);
      final y = sh * 0.4 + dart * 26 + math.sin(v * math.pi * 2) * 44;
      return DelightLayer(children: [
        Box(left: 0, top: 0, w: 92, h: 54, dx: x, dy: y, deg: math.cos(v * math.pi * 7) * 9, children: [
          // wings: two long, narrow pairs sweeping back, shimmering as they beat
          _wing(-30, 0),
          _wing(-54, 1),
          _wing(30, 1),
          _wing(54, 0),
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
        ]),
      ]);
    });
  }
}

// ---- Carrot harvest: a leafy carrot pops up out of the soil -----------------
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
  // yanked up out of the ground
  late final pull = once(640, curve: const BackOut(2.2), delay: 520);
  // wiggles once it is free: withRepeat(sequence(to 1, to -1), 5, true), 150ms steps
  late final wob = once(1500, delay: 1140);
  late final exit = manual();

  static const _wobKeys = [0.0, 1.0, -1.0, 1.0, 0.0, 1.0, -1.0, 1.0, 0.0, 1.0, -1.0];
  static const _leaves = [
    (deg: -38.0, h: 30.0, c: _carrotLeaf),
    (deg: -20.0, h: 40.0, c: Color(0xFF63BE67)),
    (deg: -3.0, h: 46.0, c: _carrotLeaf),
    (deg: 14.0, h: 41.0, c: Color(0xFF63BE67)),
    (deg: 32.0, h: 32.0, c: _carrotLeaf),
  ];

  @override
  void initState() {
    super.initState();
    after(2700, () => exit.to(1, 480, curve: _inOutQuad).whenComplete(() {
          if (mounted) finish(widget.onDone);
        }));
  }

  Widget _fleck(int i, double pv) {
    final dir = (i - 3) * 0.5;
    final t = interp(pv, const [0, 0.6], const [0, 1], clamp: true);
    final hop = math.sin(math.pi * math.min(1, t)) * 24;
    return Box(
      bottom: 52,
      left: 78,
      w: 5,
      h: 5,
      r: 2,
      color: _soilDk,
      bw: 1,
      opacity: t > 0 && t < 1 ? 1 - t * 0.4 : 0,
      dx: dir * 16 * t,
      dy: -hop + t * t * 18,
    );
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final pv = pull.value;
        final wv = _keys(wob.raw * 1500, _wobKeys, 150);
        return DelightLayer(alignment: Alignment.center, children: [
          Box(w: 160, h: 190, opacity: 1 - exit.value, children: [
            Box(left: 48, bottom: 64, w: 64, h: 100, dy: interp(pv, const [0, 1], const [54, -42], clamp: true), deg: wv * 4, children: [
              // leafy top: a fuller, feathery crown
              for (final f in _leaves)
                Box(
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
                  deg: f.deg,
                ),
              // body: a plain, slightly wide downward triangle
              const _Tri(left: 7, top: 30, w: 50, h: 80, color: Pal.ink),
              const _Tri(left: 12, top: 33, w: 40, h: 70, color: _carrot),
              for (final (i, ty) in const [46.0, 62.0, 78.0].indexed)
                Box(top: ty, left: (64 - (28 - i * 7)) / 2, w: 28 - i * 7.0, h: 2, color: _carrotDk, r: 1),
            ]),
            // soil mound, in front, hides the buried carrot
            const Box(left: 14, bottom: 34, w: 132, h: 34, color: _soil, bw: 2.5, r: 16),
            const Box(left: 14, bottom: 28, w: 132, h: 12, color: _soilDk, opacity: 0.5, r: 6),
            for (var i = 0; i < 7; i++) _fleck(i, pv),
          ]),
        ]);
      });
}

// ---- Beehive: bees orbit a stacked box hive (apiculture / pollination) ------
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
  late final enter = once(440, curve: const BackOut(1.3));
  late final spin = loop(2800); // bees orbit
  late final flap = loop(90, curve: _inOutQuad, reverse: true);
  late final exit = manual();

  @override
  void initState() {
    super.initState();
    after(2900, () => exit.to(1, 460, curve: _inOutQuad).whenComplete(() {
          if (mounted) finish(widget.onDone);
        }));
  }

  Widget _bee(int i) {
    final baseA = (i / 5) * math.pi * 2;
    final rx = 60.0 + (i % 2) * 14;
    final ry = 50.0 + (i % 3) * 8;
    final dir = i.isOdd ? 1 : -1;
    final a = baseA + spin.value * math.pi * 2 * dir;
    final f = flap.value;
    return Box(left: 84, bottom: 58, w: 14, h: 10, dx: math.cos(a) * rx, dy: -math.sin(a) * ry, children: [
      Box(left: 2, top: -3, w: 7, h: 5, r: 3, color: Pal.wing, bw: 1, origin: Alignment.bottomCenter, opacity: 0.6 + f * 0.4, scaleX: 0.4 + f * 0.6),
      const Box(left: 0, top: 2, w: 12, h: 8, r: 4, color: Pal.yellow, bw: 1.5),
      const Box(left: 4, top: 2, w: 2, h: 8, color: Pal.ink),
      const Box(left: 8, top: 2, w: 2, h: 8, color: Pal.ink),
    ]);
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final e = enter.value;
        return DelightLayer(alignment: Alignment.center, children: [
          Box(
            w: 180,
            h: 175,
            opacity: math.min(1, e * 1.4) * (1 - exit.value),
            scale: 0.7 + 0.3 * math.min(1, e),
            children: [
              // legs + landing board
              const Box(bottom: 0, left: 56, w: 6, h: 12, color: _hiveWood, bw: 2),
              const Box(bottom: 0, left: 118, w: 6, h: 12, color: _hiveWood, bw: 2),
              const Box(bottom: 10, left: 44, w: 92, h: 10, color: _hiveWood, bw: 2.5, r: 3),
              // bottom box (brood chamber) with frame lines
              Box(bottom: 19, left: 52, w: 76, h: 36, color: _hive, bw: 3, r: 4, children: [
                for (final lx in const [16.0, 30.0, 44.0, 58.0]) Box(left: lx, top: 5, w: 2, h: 26, color: _hiveDk),
              ]),
              // entrance slot
              const Box(bottom: 21, left: 74, w: 32, h: 7, color: Color(0xFF3A2A1A), bw: 2, r: 2),
              // top box (super) with frame lines
              Box(bottom: 55, left: 57, w: 66, h: 30, color: _hive, bw: 3, r: 4, children: [
                for (final lx in const [14.0, 27.0, 40.0, 53.0]) Box(left: lx, top: 5, w: 2, h: 20, color: _hiveDk),
              ]),
              // telescoping lid + gable roof
              const Box(bottom: 83, left: 50, w: 80, h: 12, color: _hiveWood, bw: 3, r: 3),
              const Box(
                bottom: 93,
                left: 62,
                w: 56,
                h: 14,
                color: _hiveWood,
                bw: 3,
                radius: BorderRadius.vertical(top: Radius.circular(9)),
              ),
              // orbiting bees
              for (var i = 0; i < 5; i++) _bee(i),
            ],
          ),
        ]);
      });
}

// ---- Apple with a cheeky caterpillar poking out, smiling --------------------
const _apple = Color(0xFFD83C34);
const _appleDk = Color(0xFFA82A24);
const _appleStem = Color(0xFF6B4A2A);
const _appleLeaf = Color(0xFF4FAF5B);
const _cat = Color(0xFF7AC74F);
const _catDk = Color(0xFF5FA838);

class AppleWorm extends StatefulWidget {
  const AppleWorm({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<AppleWorm> createState() => _AppleWormState();
}

class _AppleWormState extends State<AppleWorm> with TickerProviderStateMixin, DelightScene {
  late final enter = once(440, curve: const BackOut(1.3));
  late final peek = once(560, curve: const BackOut(2.4), delay: 440); // caterpillar emerges
  late final wig = loop(1320, delay: 1020); // head bob and wiggle, 330ms steps
  late final sway = loop(4000); // apple sways, 1000ms steps
  late final exit = manual();

  @override
  void initState() {
    super.initState();
    after(2900, () => exit.to(1, 460, curve: _inOutQuad).whenComplete(() {
          if (mounted) finish(widget.onDone);
        }));
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final e = enter.value;
        final pk = peek.value;
        final w = _keys(wig.raw * 1320, _swayKeys, 330);
        final s = _keys(sway.raw * 4000, _swayKeys, 1000);
        // RN [rotate, translateY]: the lift runs along the rotated axis.
        final hDeg = w * 11, hTy = w * -1;
        return DelightLayer(alignment: Alignment.center, children: [
          Box(
            w: 160,
            h: 150,
            center: true,
            opacity: math.min(1, e * 1.4) * (1 - exit.value),
            scale: 0.7 + 0.3 * math.min(1, e),
            children: [
              Box(w: 150, h: 120, origin: Alignment.bottomCenter, deg: s * 3, children: [
                // stem + leaf, nestled in the top dimple
                const Box(top: 2, left: 56, w: 5, h: 20, color: _appleStem, bw: 1.5, r: 2, deg: -12),
                const Box(
                  top: 2,
                  left: 60,
                  w: 24,
                  h: 15,
                  color: _appleLeaf,
                  bw: 2,
                  radius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                    topRight: Radius.circular(3),
                    bottomLeft: Radius.circular(3),
                  ),
                  deg: 12,
                ),
                // apple body: two lobes give it a dimple at the top, not a perfect circle
                const Box(top: 22, left: 16, w: 54, h: 62, r: 27, color: _apple, bw: 3),
                const Box(top: 22, left: 48, w: 54, h: 62, r: 27, color: _apple, bw: 3),
                const Box(top: 31, left: 33, w: 52, h: 46, r: 22, color: _apple),
                const Box(top: 34, left: 27, w: 15, h: 11, r: 6, color: Color(0x73FFFFFF)),
                // hole the worm lives in
                const Box(top: 44, left: 78, w: 24, h: 24, r: 12, color: _appleDk, bw: 2.5),
                // the caterpillar rears up out of the hole
                Box(
                  top: 4,
                  left: 78,
                  w: 56,
                  h: 70,
                  opacity: math.min(1, pk * 1.8),
                  dy: interp(pk, const [0, 1], const [20, 0], clamp: true),
                  children: [
                    // body segments curving upward
                    const Box(left: 8, top: 46, w: 15, h: 15, r: 8, color: _catDk, bw: 2),
                    const Box(left: 13, top: 34, w: 16, h: 16, r: 8, color: _cat, bw: 2),
                    const Box(left: 16, top: 22, w: 16, h: 16, r: 8, color: _catDk, bw: 2),
                    // head at the top, looking up
                    Box(
                      left: 9,
                      top: 2,
                      w: 26,
                      h: 26,
                      origin: Alignment.bottomCenter,
                      deg: hDeg,
                      dx: -hTy * math.sin(rad(hDeg)),
                      dy: hTy * math.cos(rad(hDeg)),
                      children: [
                        const Box(left: 0, top: 0, w: 26, h: 26, r: 13, color: _cat, bw: 2.5),
                        Box(top: -8, left: 6, w: 2, h: 10, color: Pal.ink, r: 1, origin: Alignment.bottomCenter, deg: -20 + w * 12),
                        Box(top: -8, left: 18, w: 2, h: 10, color: Pal.ink, r: 1, origin: Alignment.bottomCenter, deg: 20 + w * 12),
                        const Box(top: -10, left: 3, w: 5, h: 5, r: 3, color: Pal.ink),
                        const Box(top: -10, left: 18, w: 5, h: 5, r: 3, color: Pal.ink),
                        const Box(top: 7, left: 6, w: 5, h: 5, r: 3, color: Pal.ink),
                        const Box(top: 7, left: 15, w: 5, h: 5, r: 3, color: Pal.ink),
                        // the smile
                        Positioned(
                          top: 14,
                          left: 7,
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
                    ),
                  ],
                ),
              ]),
            ],
          ),
        ]);
      });
}

// ---- Corn: a cob of kernels in its husk, swaying ---------------------------
const _corn = Color(0xFFF4C430);
const _cornDk = Color(0xFFD49B1E);
const _husk = Color(0xFF5FA838);
const _huskDk = Color(0xFF4A8C2E);

class Corn extends StatefulWidget {
  const Corn({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Corn> createState() => _CornState();
}

class _CornState extends State<Corn> with TickerProviderStateMixin, DelightScene {
  late final enter = once(440, curve: const BackOut(1.3));
  late final sway = loop(3800); // 950ms steps
  late final exit = manual();

  @override
  void initState() {
    super.initState();
    after(2700, () => exit.to(1, 460, curve: _inOutQuad).whenComplete(() {
          if (mounted) finish(widget.onDone);
        }));
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final e = enter.value;
        final s = _keys(sway.raw * 3800, _swayKeys, 950);
        return DelightLayer(alignment: Alignment.center, children: [
          Box(
            w: 140,
            h: 180,
            opacity: math.min(1, e * 1.4) * (1 - exit.value),
            scale: 0.7 + 0.3 * math.min(1, e),
            children: [
              Box(bottom: 10, left: 50, w: 40, h: 160, origin: Alignment.bottomCenter, deg: s * 4, children: [
                // husk leaves
                const Box(bottom: 0, left: -10, w: 22, h: 72, color: _husk, bw: 2, r: 10, origin: Alignment.bottomRight, deg: -16),
                const Box(bottom: 0, right: -10, w: 22, h: 72, color: _husk, bw: 2, r: 10, origin: Alignment.bottomLeft, deg: 16),
                const Box(bottom: 0, left: 10, w: 20, h: 62, color: _huskDk, bw: 2, r: 9),
                // the cob with a kernel grid
                Box(bottom: 38, left: 3, w: 34, h: 98, color: _corn, bw: 2.5, r: 17, clip: true, children: [
                  for (var c = 0; c < 3; c++) Box(left: 8 + c * 9.0, top: 0, w: 1.5, h: 98, color: _cornDk, opacity: 0.55),
                  for (var r = 0; r < 7; r++) Box(top: 8 + r * 13.0, left: 0, w: 34, h: 1.5, color: _cornDk, opacity: 0.55),
                ]),
                // silk tuft
                for (final x in const [-8.0, 0.0, 8.0])
                  Box(bottom: 130, left: 18 + x, w: 2, h: 14, color: const Color(0xFFCAA15A), r: 1, origin: Alignment.bottomCenter, deg: x * 2),
              ]),
            ],
          ),
        ]);
      });
}

// ---- Grapes: a bunch hangs from the vine and sways -------------------------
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
  late final enter = once(440, curve: const BackOut(1.2));
  late final sway = loop(4000); // 1000ms steps, eased in/out sine
  late final exit = manual();

  @override
  void initState() {
    super.initState();
    after(2800, () => exit.to(1, 460, curve: _inOutQuad).whenComplete(() {
          if (mounted) finish(widget.onDone);
        }));
  }

  // RN flex rows: 19px grapes with -2 side margins (15px pitch), rows overlap 7px.
  List<Widget> _bunch() => [
        for (final (r, count) in _grapeRows.indexed)
          for (var c = 0; c < count; c++)
            Box(
              left: (72 - 15.0 * count) / 2 + c * 15 - 2,
              top: r * 12.0,
              w: 19,
              h: 19,
              r: 10,
              color: (r + c).isOdd ? _grape : _grapeDk,
              bw: 2,
            ),
      ];

  @override
  Widget build(BuildContext context) => animate((_) {
        final e = enter.value;
        final s = _keys(sway.raw * 4000, _swayKeys, 1000, curve: Curves.easeInOutSine);
        return DelightLayer(alignment: Alignment.center, children: [
          Box(
            w: 150,
            h: 180,
            opacity: math.min(1, e * 1.4) * (1 - exit.value),
            scale: 0.75 + 0.25 * math.min(1, e),
            children: [
              // stem, then a leaf attached at its top
              const Box(top: 20, left: 70, w: 5, h: 22, color: Color(0xFF6B4A2A), bw: 1.5, r: 2),
              const Box(
                top: 8,
                left: 73,
                w: 28,
                h: 16,
                color: _grapeLeaf,
                bw: 2,
                radius: BorderRadius.only(
                  topLeft: Radius.circular(9),
                  topRight: Radius.circular(9),
                  bottomRight: Radius.circular(9),
                  bottomLeft: Radius.circular(3),
                ),
                origin: Alignment.bottomLeft,
                deg: 28,
              ),
              const Box(top: 16, left: 74, w: 12, h: 1.5, color: Pal.ink, opacity: 0.4, origin: Alignment.centerLeft, deg: 28),
              // hanging bunch
              Box(top: 40, left: 39, w: 72, h: 55, origin: Alignment.topCenter, deg: s * 6, children: _bunch()),
            ],
          ),
        ]);
      });
}
