// Delights ported from components/Delights.tsx (group C): Pumpkin, Mushrooms,
// Wheat, SeedSprout, HoneyDrip, SunflowerGrow, plus LeafBurst.tsx and
// GrowingPlant.tsx.
//
// Notes on the translation:
// * Reanimated's `withTiming` without an easing uses Easing.inOut(Easing.quad),
//   so those map to Curves.easeInOutQuad here.
// * A shared value animated in steps (in, then out) is modelled as two `once()`
//   timelines composed (`inT.value - outT.value`), which keeps Back overshoot
//   (manual `.to()` would clamp it to 0..1).
// * `withRepeat(withSequence(to 1, to -1), -1, true)` from 0 is `_swing`: a
//   0 -> 1 leg, then endless 1 <-> -1 legs of the same duration.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'kit.dart';
import 'pool.dart';

const _soil = Color(0xFF7A4A28);
const _seedBrown = Color(0xFF8A5A2B);
const _inOutQuad = Curves.easeInOutQuad;

/// RN `withRepeat(withSequence(withTiming(1), withTiming(-1)), -1, true)`
/// starting from 0. Read it with [_sw] (-1..1).
extension on DelightScene {
  Timeline swing(int leg, {Curve curve = _inOutQuad, int delay = 0}) {
    // Stored as 0..1 (the controller is bounded), 0.5 == sway 0.
    final t = manual(initial: 0.5);
    void go(double target) => t.to(target, leg, curve: curve).then((_) {
          if (mounted) go(1 - target);
        });
    delay > 0 ? after(delay, () => go(1)) : go(1);
    return t;
  }
}

double _sw(Timeline t) => t.value * 2 - 1;

// ---- Pumpkin: a ridged gourd with a stem and a curly tendril ----------------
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
  late final Timeline enter, sway, exit;

  @override
  void initState() {
    super.initState();
    enter = once(460, curve: const BackOut(1.3));
    sway = swing(1050, curve: Curves.easeInOutSine);
    exit = once(460, curve: _inOutQuad, delay: 2700, onDone: () => finish(widget.onDone));
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final e = enter.value;
        return DelightLayer(alignment: Alignment.center, children: [
          Box(
            w: 160,
            h: 140,
            opacity: math.min(1, e * 1.4) * (1 - exit.value),
            scale: 0.7 + 0.3 * math.min(1, e),
            children: [
              Box(bottom: 10, left: 15, w: 130, h: 118, origin: Alignment.bottomCenter, deg: _sw(sway) * 3, children: [
                // stem
                const Box(top: 8, left: 60, w: 9, h: 20, color: _pumpkinStem, bw: 2, r: 3, deg: -8),
                // curly tendril (a circle with only its top + left borders drawn)
                Box(top: 6, left: 72, w: 14, h: 14, deg: 20, children: [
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
              ]),
            ],
          ),
        ]);
      });
}

/// RN: borderRadius 8 circle, 2.5 vine border, right + bottom borders
/// transparent. That leaves a half ring from the top-right diagonal, over the
/// top and left, to the bottom-left diagonal.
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

// ---- Mushrooms: edible brown-capped mushrooms pop up from the soil in sequence
const _mushCap = Color(0xFFB07A45);
const _mushCapDk = Color(0xFF946134);
const _mushStem = Color(0xFFF1EAD6);

class _Mush {
  const _Mush(this.x, this.capW, this.capH, this.stemW, this.stemH, this.delay);
  final double x, capW, capH, stemW, stemH, delay;
}

const _mushSet = [
  _Mush(100, 46, 26, 16, 22, 0),
  _Mush(140, 34, 20, 12, 16, 0.22),
  _Mush(62, 30, 18, 11, 15, 0.42),
];

class Mushrooms extends StatefulWidget {
  const Mushrooms({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Mushrooms> createState() => _MushroomsState();
}

class _MushroomsState extends State<Mushrooms> with TickerProviderStateMixin, DelightScene {
  late final Timeline up, down;

  @override
  void initState() {
    super.initState();
    up = once(1200, curve: const BackOut(2));
    // Retract back down into the soil the way they popped up: a little
    // anticipation, then sink, instead of just fading away.
    down = once(720, curve: const BackIn(1.5), delay: 2700, onDone: () => finish(widget.onDone));
  }

  Widget _mushroom(_Mush m, double pop) {
    final t = interp(pop, [m.delay, m.delay + 0.5], const [0, 1], clamp: true);
    return Box(
      bottom: 18,
      left: m.x - m.capW / 2,
      w: m.capW,
      h: m.capH + m.stemH,
      center: true,
      origin: Alignment.bottomCenter,
      scale: t,
      children: [
        Box(bottom: 0, w: m.stemW, h: m.stemH + 6, color: _mushStem, bw: 2, r: m.stemW / 2),
        Box(
          bottom: m.stemH,
          w: m.capW,
          h: m.capH,
          color: _mushCap,
          bw: 2.5,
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
        final pop = up.value - down.value;
        // Opacity tracks pop so the scene fades in on the way up and out as they sink.
        return DelightLayer(alignment: Alignment.center, children: [
          Box(w: 200, h: 150, opacity: math.max(0, math.min(1, pop * 3)), children: [
            const Box(
              bottom: 0,
              left: 12,
              w: 176,
              h: 26,
              color: _soil,
              bw: 2.5,
              radius: BorderRadius.vertical(top: Radius.circular(14)),
            ),
            for (final m in _mushSet) _mushroom(m, pop),
          ]),
        ]);
      });
}

// ---- Wheat (stalks sway in the breeze) --------------------------------------
const _wheat = Color(0xFFE0B84A);
const _wheatStalk = Color(0xFF7FA05A);

class Wheat extends StatefulWidget {
  const Wheat({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Wheat> createState() => _WheatState();
}

class _WheatState extends State<Wheat> with TickerProviderStateMixin, DelightScene {
  late final Timeline enterIn, enterOut, sway;

  @override
  void initState() {
    super.initState();
    enterIn = once(400, curve: _inOutQuad);
    sway = swing(820);
    enterOut = once(460, curve: _inOutQuad, delay: 2400, onDone: () => finish(widget.onDone));
  }

  Widget _stalk(double x, int i) {
    final phase = i.isEven ? 1 : -1;
    final h = 96.0 + (i % 2) * 16;
    return Box(
      bottom: 10,
      left: 75 + x - 8,
      w: 16,
      h: h,
      center: true,
      origin: Alignment.bottomCenter,
      deg: _sw(sway) * phase * 6,
      children: [
        const Box(top: -8, w: 1.5, h: 11, color: _wheat),
        const Box(top: 0, w: 14, h: 28, r: 7, color: _wheat, bw: 2),
        Box(top: 28, w: 3, h: h - 28, color: _wheatStalk, bw: 1),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => animate((_) => DelightLayer(alignment: Alignment.center, children: [
        Box(w: 150, h: 150, opacity: enterIn.value - enterOut.value, children: [
          for (final (i, x) in const [-30.0, -11.0, 9.0, 28.0].indexed) _stalk(x, i),
        ]),
      ]));
}

// ---- SeedSprout: a seed drops into the soil, then a two-leaf sprout unfurls --
class SeedSprout extends StatefulWidget {
  const SeedSprout({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<SeedSprout> createState() => _SeedSproutState();
}

class _SeedSproutState extends State<SeedSprout> with TickerProviderStateMixin, DelightScene {
  late final Timeline drop, grow, exit;

  @override
  void initState() {
    super.initState();
    drop = once(520, curve: Curves.easeInCubic);
    grow = once(1000, curve: const BackOut(1.6), delay: 540);
    exit = once(460, curve: _inOutQuad, delay: 2600, onDone: () => finish(widget.onDone));
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final g = grow.value;
        final leafO = interp(g, const [0.45, 0.85], const [0, 1], clamp: true);
        final leafS = interp(g, const [0.45, 1], const [0, 1], clamp: true);
        return DelightLayer(alignment: Alignment.center, children: [
          Box(w: 140, h: 150, center: true, opacity: 1 - exit.value, children: [
            const Box(
              bottom: 0,
              w: 130,
              h: 24,
              color: _soil,
              bw: 2.5,
              radius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            // the falling seed
            Box(
              bottom: 14,
              w: 16,
              h: 22,
              color: _seedBrown,
              bw: 2.5,
              r: 8,
              opacity: 1 - math.min(1, g * 2.5),
              dy: interp(drop.value, const [0, 1], const [-70, 0]),
            ),
            // the sprout, growing from the soil line
            Box(
              bottom: 20,
              w: 8,
              h: 74,
              color: Pal.leaf,
              bw: 2,
              r: 4,
              center: true,
              origin: Alignment.bottomCenter,
              scaleY: g,
              children: [
                Box(
                  top: -4,
                  left: -22,
                  w: 30,
                  h: 18,
                  color: Pal.leaf,
                  bw: 2,
                  radius: const BorderRadius.only(
                    topLeft: Radius.circular(18),
                    bottomRight: Radius.circular(18),
                    topRight: Radius.circular(4),
                    bottomLeft: Radius.circular(4),
                  ),
                  origin: Alignment.bottomRight,
                  opacity: leafO,
                  scale: leafS,
                  deg: -38,
                ),
                Box(
                  top: -4,
                  right: -22,
                  w: 30,
                  h: 18,
                  color: Pal.leaf,
                  bw: 2,
                  radius: const BorderRadius.only(
                    topRight: Radius.circular(18),
                    bottomLeft: Radius.circular(18),
                    topLeft: Radius.circular(4),
                    bottomRight: Radius.circular(4),
                  ),
                  origin: Alignment.bottomLeft,
                  opacity: leafO,
                  scale: leafS,
                  deg: 38,
                ),
              ],
            ),
          ]),
        ]);
      });
}

// ---- HoneyDrip: a golden honey drop swells on a dipper and falls into a jar --
const _honey = Color(0xFFF0A92B);
const _honeyDk = Color(0xFFD68A13);

class HoneyDrip extends StatefulWidget {
  const HoneyDrip({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<HoneyDrip> createState() => _HoneyDripState();
}

class _HoneyDripState extends State<HoneyDrip> with TickerProviderStateMixin, DelightScene {
  late final Timeline enter, swell, fall, exit;

  @override
  void initState() {
    super.initState();
    enter = once(420, curve: const BackOut(1.5));
    swell = once(700, curve: Curves.easeOutCubic, delay: 480);
    fall = once(620, curve: Curves.easeInQuad, delay: 1220);
    exit = once(440, curve: _inOutQuad, delay: 2500, onDone: () => finish(widget.onDone));
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final e = enter.value;
        final f = fall.value;
        return DelightLayer(alignment: Alignment.center, children: [
          Box(
            w: 150,
            h: 150,
            center: true,
            opacity: math.min(1, e * 1.6) * (1 - exit.value),
            scale: 0.7 + 0.3 * e,
            children: [
              // dipper handle
              const Box(top: 4, w: 8, h: 40, color: _seedBrown, bw: 2, r: 4),
              // dipper head
              const Box(top: 40, w: 34, h: 26, color: _honey, bw: 2.5, r: 8),
              // the falling honey drop
              Box(
                top: 64,
                w: 16,
                h: 22,
                color: _honey,
                bw: 2.5,
                r: 9,
                opacity: interp(f, const [0.9, 1], const [1, 0], clamp: true),
                dy: interp(f, const [0, 1], const [0, 78]),
                scaleY: 0.4 + 0.6 * swell.value,
              ),
              // the jar
              const Box(bottom: 6, w: 62, h: 52, color: _honeyDk, bw: 3, r: 12, center: true, children: [
                Box(top: -8, w: 40, h: 12, color: Pal.paper, bw: 2.5, r: 5),
              ]),
            ],
          ),
        ]);
      });
}

// ---- SunflowerGrow: a sunflower shoots up, petals fan out, the face smiles ---
const _sunPetal = Color(0xFFF4C430);
const _sunCenter = Color(0xFF7A4A28);

class SunflowerGrow extends StatefulWidget {
  const SunflowerGrow({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<SunflowerGrow> createState() => _SunflowerGrowState();
}

class _SunflowerGrowState extends State<SunflowerGrow> with TickerProviderStateMixin, DelightScene {
  late final Timeline grow, bloom, sway, exit;

  @override
  void initState() {
    super.initState();
    grow = once(780, curve: const BackOut(1.4));
    bloom = once(620, curve: const BackOut(2), delay: 700);
    sway = swing(900, delay: 1300);
    exit = once(460, curve: _inOutQuad, delay: 2800, onDone: () => finish(widget.onDone));
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final g = grow.value;
        return DelightLayer(alignment: Alignment.center, children: [
          Box(w: 160, h: 180, center: true, opacity: 1 - exit.value, children: [
            const Box(
              bottom: 0,
              w: 130,
              h: 22,
              color: _soil,
              bw: 2.5,
              radius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            Box(
              bottom: 18,
              w: 9,
              h: 108,
              color: Pal.leaf,
              bw: 2,
              r: 4,
              center: true,
              origin: Alignment.bottomCenter,
              scaleY: g,
              children: [
                const Box(
                  bottom: 34,
                  left: -26,
                  w: 30,
                  h: 16,
                  color: Pal.leaf,
                  bw: 2,
                  radius: BorderRadius.only(topLeft: Radius.circular(16), bottomRight: Radius.circular(16)),
                  deg: -28,
                ),
                // flower head, anchored to the top of the stem
                Box(
                  top: -58,
                  w: 96,
                  h: 96,
                  center: true,
                  opacity: interp(g, const [0.7, 1], const [0, 1], clamp: true),
                  scale: bloom.value,
                  deg: _sw(sway) * 6,
                  children: [
                    for (var i = 0; i < 12; i++)
                      Box(w: 96, h: 96, deg: i * 30.0, center: true, children: const [
                        Box(
                          top: 0,
                          w: 16,
                          h: 30,
                          color: _sunPetal,
                          bw: 2,
                          radius: BorderRadius.vertical(top: Radius.circular(9), bottom: Radius.circular(4)),
                        ),
                      ]),
                    Box(
                      w: 46,
                      h: 46,
                      r: 23,
                      color: _sunCenter,
                      bw: 3,
                      children: [
                        Center(
                          child: Row(mainAxisSize: MainAxisSize.min, spacing: 8, children: const [
                            Box(w: 5, h: 5, r: 3, color: Pal.paper),
                            Box(w: 5, h: 5, r: 3, color: Pal.paper),
                          ]),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ]),
        ]);
      });
}

// ---- LeafBurst (components/LeafBurst.tsx) -------------------------------------
// A gust of wind sweeps a handful of big hand-drawn leaves across the screen.
// They tumble and drift upward on the breeze, with wind streak lines showing
// the gust.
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
  late final List<Timeline> gusts, leaves;

  @override
  void initState() {
    super.initState();
    gusts = [
      for (var i = 0; i < _nGusts; i++)
        once(820 + (i % 3) * 140, curve: Curves.easeOutQuad, delay: (i % 3) * 160),
    ];
    leaves = [
      for (var i = 0; i < _nLeaves; i++)
        once(1600 + (i % 4) * 170, curve: _inOutQuad, delay: (i % 4) * 90),
    ];
    after(2200, () => finish(widget.onDone));
  }

  // A wind streak line that whooshes across to show the gust.
  Widget _gust(int i, double t, double sw, double sh) {
    final y = sh * (0.18 + ((i * 0.17) % 0.62));
    final len = 46.0 + (i % 3) * 26;
    final x = interp(t, const [0, 1], [-140, sw + 140]);
    final fade = t < 0.18 ? t / 0.18 : (t > 0.7 ? (1 - t) / 0.3 : 1.0);
    return Box(
      left: 0,
      top: 0,
      w: len,
      h: 13,
      opacity: fade * 0.45,
      dx: x,
      dy: y + math.sin(t * math.pi * 2 + i) * 9,
      children: [
        Box(left: 0, top: 0, w: len, h: 3, r: 2, color: const Color(0xE66E806E)),
        Box(left: 10, top: 10, w: len * 0.55, h: 3, r: 2, color: const Color(0xB36E806E), deg: -6),
      ],
    );
  }

  Widget _leaf(int i, double t, double sw, double sh) {
    final size = 28.0 + (i % 3) * 11; // bigger leaves: 28 to 50
    final startY = sh * (0.16 + ((i * 0.13) % 0.6));
    final rise = -36.0 - (i % 3) * 34; // blown upward on the gust
    final dir = i.isEven ? 1 : -1;
    final x = interp(t, const [0, 1], [-80, sw + 80]);
    final y = startY + rise * t + math.sin(t * math.pi * 3 + i) * 24; // turbulence
    final rot = dir * (t * 430 + math.sin(t * 11) * 34); // tumbling
    final fade = t < 0.1 ? t / 0.1 : (t > 0.85 ? (1 - t) / 0.15 : 1.0);
    final w = size, h = size * 0.74;
    return Box(
      left: 0,
      top: 0,
      w: w,
      h: h + 6,
      opacity: fade,
      dx: x,
      dy: y,
      deg: rot,
      children: [_drawnLeaf(size, _leafColors[i % _leafColors.length])],
    );
  }

  @override
  Widget build(BuildContext context) {
    final sw = screenW(context), sh = screenH(context);
    return animate((_) => DelightLayer(children: [
          for (var i = 0; i < _nGusts; i++) _gust(i, gusts[i].value, sw, sh),
          for (var i = 0; i < _nLeaves; i++) _leaf(i, leaves[i].value, sw, sh),
        ]));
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
// A hand-drawn sunflower: stem grows, two leaves pop, petals bloom open, sways.
const _gpStem = Color(0xFF3F9A57);
const _gpLeaf = Color(0xFF4FAF5B);
const _gpPetal = Color(0xFFF3B829);
const _gpPetalD = Color(0xFFE09A16);
const _gpCore = Color(0xFF5A3A1C);
const _gpPot = Color(0xFFC87F4A);
const _gpPotRim = Color(0xFFD8915A);
const _gpBase = 70.0; // horizontal centre (container is 140 wide)
const _gpPetals = 12;
const _gpFlowerBottom = 98.0; // flower-head centre, from container bottom (taller trunk)

class GrowingPlant extends StatefulWidget {
  const GrowingPlant({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<GrowingPlant> createState() => _GrowingPlantState();
}

class _GrowingPlantState extends State<GrowingPlant> with TickerProviderStateMixin, DelightScene {
  late final Timeline p, fadeIn, fadeOut, sway;

  @override
  void initState() {
    super.initState();
    fadeIn = once(220, curve: _inOutQuad);
    sway = swing(950);
    // The fade out starts when the grow finishes (RN: chained in its callback).
    p = once(1900, curve: Curves.easeOutCubic);
    fadeOut = once(520, curve: _inOutQuad, delay: 1900, onDone: () => finish(widget.onDone));
  }

  Widget _petal(int i, double progress) {
    final angleDeg = i * (360 / _gpPetals);
    final a = rad(angleDeg);
    final t = interp(progress, const [0.5, 0.86], const [0, 1], clamp: true);
    final r = 20 * t;
    // base position: centred on the flower head
    return Box(
      bottom: _gpFlowerBottom - 13,
      left: _gpBase - 6,
      w: 12,
      h: 26,
      r: 6,
      color: i.isEven ? _gpPetal : _gpPetalD,
      bw: 1.5,
      opacity: t,
      dx: math.cos(a) * r,
      dy: -math.sin(a) * r,
      deg: -angleDeg + 90,
      scale: 0.5 + 0.5 * t,
    );
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final v = p.value;
        final stemH = interp(v, const [0, 0.5], const [0, _gpFlowerBottom - 38], clamp: true);
        final sl = interp(v, const [0.28, 0.5], const [0, 1], clamp: true);
        final sr = interp(v, const [0.34, 0.56], const [0, 1], clamp: true);
        final sc = interp(v, const [0.5, 0.72], const [0, 1], clamp: true);
        return DelightLayer(alignment: Alignment.center, children: [
          Box(w: 140, h: 170, opacity: fadeIn.value - fadeOut.value, deg: _sw(sway) * 3, children: [
            // stem (RN/Yoga never draws a bordered view smaller than its borders)
            Box(bottom: 38, left: _gpBase - 3, w: 6, h: math.max(4, stemH), color: _gpStem, bw: 2, r: 4),
            // two leaves on the stem: smaller ovals that angle up + out from the base
            Box(bottom: 52, left: _gpBase - 8, w: 16, h: 24, r: 8, color: _gpLeaf, bw: 2, origin: Alignment.bottomCenter, opacity: sl, scale: sl, deg: -42),
            Box(bottom: 52, left: _gpBase - 8, w: 16, h: 24, r: 8, color: _gpLeaf, bw: 2, origin: Alignment.bottomCenter, opacity: sr, scale: sr, deg: 42),
            // flower head: petals + core, centred on the stem top
            for (var i = 0; i < _gpPetals; i++) _petal(i, v),
            Box(bottom: _gpFlowerBottom - 15, left: _gpBase - 15, w: 30, h: 30, r: 15, color: _gpCore, bw: 2.5, opacity: sc, scale: sc),
            // terracotta pot
            const Box(
              bottom: 0,
              left: _gpBase - 25,
              w: 50,
              h: 28,
              color: _gpPot,
              bw: 2.5,
              radius: BorderRadius.vertical(bottom: Radius.circular(12)),
            ),
            const Box(bottom: 25, left: _gpBase - 30, w: 60, h: 12, color: _gpPotRim, bw: 2.5, r: 5),
          ]),
        ]);
      });
}

final List<DelightEntry> kGroupC = [
  DelightEntry('Pumpkin', ({onDone}) => Pumpkin(onDone: onDone), shotsAt: const [250, 1200, 2300]),
  DelightEntry('Mushrooms', ({onDone}) => Mushrooms(onDone: onDone), shotsAt: const [350, 800, 1800]),
  DelightEntry('Wheat', ({onDone}) => Wheat(onDone: onDone), shotsAt: const [600, 1300, 2000]),
  DelightEntry('SeedSprout', ({onDone}) => SeedSprout(onDone: onDone), shotsAt: const [300, 1000, 2000]),
  DelightEntry('HoneyDrip', ({onDone}) => HoneyDrip(onDone: onDone), shotsAt: const [900, 1500, 2100]),
  DelightEntry('SunflowerGrow', ({onDone}) => SunflowerGrow(onDone: onDone), shotsAt: const [500, 1100, 2200]),
  DelightEntry('LeafBurst', ({onDone}) => LeafBurst(onDone: onDone), shotsAt: const [400, 900, 1500]),
  DelightEntry('GrowingPlant', ({onDone}) => GrowingPlant(onDone: onDone), shotsAt: const [600, 1200, 1900]),
];
