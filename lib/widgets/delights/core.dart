// Reference ports: TractorDriveBy (components/TractorDriveBy.tsx), Bee and Sun
// (components/Delights.tsx). The rest of the pool follows the same shape.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'kit.dart';

// ---- Tractor (a paper tractor putters across the bottom) -------------------
class TractorDriveBy extends StatefulWidget {
  const TractorDriveBy({super.key, this.onDone, this.bottom = 40});
  final VoidCallback? onDone;
  final double bottom;
  @override
  State<TractorDriveBy> createState() => _TractorDriveByState();
}

class _TractorDriveByState extends State<TractorDriveBy> with TickerProviderStateMixin, DelightScene {
  static const _groupW = 92.0;
  static const _green = Color(0xFF2F8F4F), _gold = Color(0xFFD8A23B);
  late final spin = loop(600);
  late final progress = once(2600, curve: Curves.easeInOutQuad, onDone: () => finish(widget.onDone));

  Widget _wheel(double left, double size, double bw, double spoke, double spokeW, double hub, bool hubBorder) => Box(
        left: left,
        bottom: 0,
        w: size,
        h: size,
        r: size / 2,
        bw: bw,
        color: Pal.paper,
        deg: spin.value * 360,
        center: true,
        children: [
          Box(w: spoke, h: spokeW, color: Pal.ink),
          Box(w: spokeW, h: spoke, color: Pal.ink),
          Box(w: hub, h: hub, r: hub / 2, color: _gold, bw: hubBorder ? 1.5 : 0),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final sw = screenW(context);
    return animate((_) {
      final p = progress.value;
      final x = interp(p, const [0, 1], [-_groupW - 24, sw + 24]);
      final bob = math.sin(p * 26) * 1.8; // bumpy road
      return DelightLayer(children: [
        Box(
          left: 0,
          bottom: widget.bottom,
          w: _groupW,
          h: 62,
          dx: x,
          dy: bob,
          children: [
            // dust puffs trailing behind
            const Box(left: -6, bottom: 2, w: 11, h: 11, r: 6, color: Color(0x38787870)),
            const Box(left: -17, bottom: 9, w: 8, h: 8, r: 4, color: Color(0x29787870)),
            // body
            const Box(left: 4, bottom: 16, w: 74, h: 19, color: _green, bw: 2.5, r: 7),
            // cabin + window
            const Box(left: 8, bottom: 30, w: 30, h: 22, color: Pal.paper, bw: 2.5, r: 6, children: [
              Box(right: 4, top: 4, w: 13, h: 9, color: Color(0xFFBCD9C6), bw: 1.5, r: 2),
            ]),
            // exhaust pipe
            const Box(left: 60, bottom: 35, w: 5, h: 14, color: Pal.ink, r: 2),
            // headlight
            const Box(left: 74, bottom: 22, w: 7, h: 7, r: 4, color: _gold, bw: 1.5),
            _wheel(6, 34, 4, 22, 2.5, 8, true), // rear (big)
            _wheel(58, 22, 3.5, 13, 2, 5, false), // front (small)
          ],
        ),
      ]);
    });
  }
}

// ---- Bee (wings flap, wavy flight) ------------------------------------------
class Bee extends StatefulWidget {
  const Bee({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Bee> createState() => _BeeState();
}

class _BeeState extends State<Bee> with TickerProviderStateMixin, DelightScene {
  late final flap = loop(85, curve: Curves.easeInOutQuad, reverse: true);
  late final p = once(2600, curve: Curves.easeInOutQuad, onDone: () => finish(widget.onDone));

  @override
  Widget build(BuildContext context) {
    final sw = screenW(context), sh = screenH(context);
    return animate((_) {
      final x = interp(p.value, const [0, 1], [-90, sw + 90]);
      final wave = math.sin(p.value * math.pi * 5);
      return DelightLayer(children: [
        Box(left: 0, top: 0, w: 62, h: 46, dx: x, dy: sh * 0.4 + wave * 44, deg: wave * 9, children: [
          // wings (flapping)
          Box(left: 14, top: 1, w: 22, h: 13, r: 8, color: Pal.wing, bw: 1.5, deg: -16 - flap.value * 44),
          Box(left: 26, top: 1, w: 22, h: 13, r: 8, color: Pal.wing, bw: 1.5, deg: 16 + flap.value * 44),
          // stinger
          const Box(left: 3, top: 21, w: 9, h: 6, color: Pal.ink, radius: BorderRadius.horizontal(right: Radius.circular(3))),
          // body with stripes
          const Box(left: 9, top: 13, w: 36, h: 24, r: 12, color: Pal.yellow, bw: 2, clip: true, children: [
            Box(left: 9, top: 0, w: 6, h: 24, color: Pal.ink),
            Box(left: 21, top: 0, w: 6, h: 24, color: Pal.ink),
          ]),
          // head
          const Box(left: 41, top: 15, w: 16, h: 16, r: 8, color: Color(0xFF23221F), bw: 2),
          // antenna
          const Box(left: 52, top: 7, w: 2, h: 9, color: Pal.ink, deg: 28),
        ]),
      ]);
    });
  }
}

// ---- Sun (rays turn, gentle pulse) ------------------------------------------
class Sun extends StatefulWidget {
  const Sun({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Sun> createState() => _SunState();
}

class _SunState extends State<Sun> with TickerProviderStateMixin, DelightScene {
  late final enter = manual();
  late final spin = loop(9000);
  late final pulse = loop(650, curve: Curves.easeInOutQuad, reverse: true);

  @override
  void initState() {
    super.initState();
    enter.to(1, 440, curve: const BackOut(1.5));
    after(2300, () => enter.to(0, 460, curve: Curves.easeInOutQuad).whenComplete(() {
          if (mounted) finish(widget.onDone);
        }));
  }

  @override
  Widget build(BuildContext context) => animate((_) {
        final e = enter.value;
        return DelightLayer(alignment: Alignment.center, children: [
          Box(
            w: 128,
            h: 128,
            center: true,
            opacity: math.min(1, e * 1.5),
            scale: 0.6 + 0.4 * e + pulse.value * 0.05,
            children: [
              Box(w: 128, h: 128, deg: spin.value * 360, children: [
                for (var i = 0; i < 12; i++)
                  Box(left: 0, top: 0, w: 128, h: 128, deg: i * 30.0, children: const [
                    Box(left: 59.5, top: 1, w: 9, h: 22, color: Pal.gold, bw: 1.5, r: 3),
                  ]),
              ]),
              const Box(w: 66, h: 66, r: 33, color: Pal.yellow, bw: 3),
            ],
          ),
        ]);
      });
}
