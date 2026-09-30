// Reference ports: TractorDriveBy (components/TractorDriveBy.tsx), Bee and Sun
// (components/Delights.tsx). The rest of the pool follows the same shape.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'kit.dart';

// ---- Tractor (hero): a paper tractor putters across the bottom ------------
// Leans back as it pulls away and forward as it brakes, hops a bump mid-road
// (squash on landing), the body rides its own suspension above the wheels,
// wheel spin matches the distance covered, exhaust puffs and dust trail
// behind in world space, and a soft shadow keeps it on the ground.
class TractorDriveBy extends StatefulWidget {
  const TractorDriveBy({super.key, this.onDone, this.bottom = 40});
  final VoidCallback? onDone;
  final double bottom;
  @override
  State<TractorDriveBy> createState() => _TractorDriveByState();
}

class _TractorDriveByState extends State<TractorDriveBy> with TickerProviderStateMixin, DelightScene {
  static const _groupW = 92.0, _groupH = 62.0, _ms = 2800;
  static const _green = Color(0xFF2F8F4F), _gold = Color(0xFFD8A23B);
  static const _puff = Color(0x66787870), _dust = Color(0x4DA08C6E);
  late final progress = once(_ms, curve: Curves.easeInOutQuad, onDone: () => finish(widget.onDone));

  // World x of the tractor's left edge at eased progress p.
  double _xAt(double p, double sw) => interp(p, const [0, 1], [-_groupW - 40, sw + 40]);

  Widget _wheel(double left, double size, double bw, double spoke, double spokeW, double hub, bool hubBorder, double deg) => Box(
        left: left,
        bottom: 0,
        w: size,
        h: size,
        r: size / 2,
        bw: bw,
        color: Pal.paper,
        deg: deg,
        center: true,
        children: [
          Box(w: spoke, h: spokeW, color: Pal.ink),
          Box(w: spokeW, h: spoke, color: Pal.ink),
          Box(w: hub, h: hub, r: hub / 2, color: _gold, bw: hubBorder ? 1.5 : 0),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final sw = screenW(context), sh = screenH(context);
    return animate((_) {
      final raw = progress.raw; // linear time 0..1
      final p = progress.value; // eased position
      final x = _xAt(p, sw);
      final secs = raw * _ms / 1000;

      // Lean: back while accelerating, forward while braking (follows easeInOut).
      final lean = seq(raw, const [(0, 0), (0.08, -4), (0.3, -0.5), (0.7, 0.5), (0.9, 3.5), (1, 0)]);
      // A bump around the middle: hop up, then squash on landing.
      final hop = seq(raw, const [(0.46, 0), (0.52, -9), (0.58, 0), (0.62, -2), (0.66, 0)]);
      final impact = seq(raw, const [(0.575, 0), (0.6, 1), (0.68, 0)], curve: Curves.easeOut);
      final (sqx, sqy) = squash(impact, amount: 0.12);
      // Suspension: the body bobs a beat behind the wheels.
      final bob = math.sin(raw * 38) * 1.4;

      // Wheel spin from distance travelled (deg = distance / circumference).
      final dist = x - _xAt(0, sw);
      final rearDeg = dist / (math.pi * 34) * 360;
      final frontDeg = dist / (math.pi * 22) * 360;

      // World-space puffs and dust: each is emitted at a moment and then stays
      // where it was left, so they trail behind instead of riding along.
      final ground = sh - widget.bottom;
      final trail = <Widget>[];
      for (var i = 0; i < 18; i++) {
        final born = i * 0.14 + 0.1;
        final age = secs - born;
        if (age < 0 || age > 1.1) continue;
        final ex = _xAt(Curves.easeInOutQuad.transform((born * 1000 / _ms).clamp(0.0, 1.0)), sw);
        final k = age / 1.1;
        final seed = math.sin(i * 12.9898) * 43758.5453;
        final jit = seed - seed.floorToDouble();
        // exhaust: rises and drifts back from the pipe
        final ps = 6 + 12 * k;
        trail.add(Box(
          left: ex + 62 - 14 * age - ps / 2,
          top: ground - _groupH + 12 - 34 * age - 8 * jit - ps / 2,
          w: ps,
          h: ps,
          r: ps,
          color: _puff,
          opacity: (1 - k) * 0.9,
        ));
        // dust: kicked up behind the rear wheel, falls back down
        if (i.isEven) {
          final ds = 4 + 5 * k;
          trail.add(Box(
            left: ex + 4 - 26 * age - 10 * jit - ds / 2,
            top: ground - 6 - 22 * age + 40 * age * age - ds / 2,
            w: ds,
            h: ds,
            r: ds,
            color: _dust,
            opacity: 1 - k,
          ));
        }
      }

      return DelightLayer(children: [
        ...trail,
        // Shadow stays on the road; it tightens when the tractor hops.
        GroundShadow(left: 0, top: ground - 6, w: 86, dx: x + 3, altitude: -hop / 12),
        Box(
          left: 0,
          bottom: widget.bottom,
          w: _groupW,
          h: _groupH,
          dx: x,
          dy: hop,
          deg: lean,
          origin: Alignment.bottomCenter,
          children: [
            // Chassis rides the suspension; wheels stay on the axle line.
            Box(left: 0, top: 0, w: _groupW, h: _groupH, dy: bob, scaleX: sqx, scaleY: sqy, origin: Alignment.bottomCenter, children: const [
              Box(left: 4, bottom: 16, w: 74, h: 19, color: _green, bw: 2.5, r: 7),
              Box(left: 8, bottom: 30, w: 30, h: 22, color: Pal.paper, bw: 2.5, r: 6, children: [
                Box(right: 4, top: 4, w: 13, h: 9, color: Color(0xFFBCD9C6), bw: 1.5, r: 2),
              ]),
              Box(left: 60, bottom: 35, w: 5, h: 14, color: Pal.ink, r: 2),
              Box(left: 74, bottom: 22, w: 7, h: 7, r: 4, color: _gold, bw: 1.5),
            ]),
            _wheel(6, 34, 4, 22, 2.5, 8, true, rearDeg),
            _wheel(58, 22, 3.5, 13, 2, 5, false, frontDeg),
          ],
        ),
      ]);
    });
  }
}

// ---- Bee (hero): loops across on a figure-8, banking into the turns --------
// Wings flap with motion-blur ghosts, antennae lag behind the body's turns,
// and a sparkle trail fades out behind it.
class Bee extends StatefulWidget {
  const Bee({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<Bee> createState() => _BeeState();
}

class _BeeState extends State<Bee> with TickerProviderStateMixin, DelightScene {
  static const _ms = 2800;
  late final flap = loop(70, curve: Curves.easeInOutQuad, reverse: true);
  late final p = once(_ms, curve: Curves.linear, onDone: () => finish(widget.onDone));

  // The flight path: a steady crossing plus a loop-the-loop in the middle
  // third and a gentle wave elsewhere.
  Offset _path(double t, double sw, double sh) {
    final travel = Curves.easeInOutSine.transform(t);
    var x = interp(travel, const [0, 1], [-90, sw + 90]);
    var y = sh * 0.4 + math.sin(t * math.pi * 3) * 26;
    // one full loop between t = 0.38 and 0.62
    final l = ((t - 0.38) / 0.24).clamp(0.0, 1.0);
    if (l > 0 && l < 1) {
      final a = Curves.easeInOutSine.transform(l) * math.pi * 2;
      x += math.sin(a) * 46;
      y += -(1 - math.cos(a)) * 46;
    }
    return Offset(x, y);
  }

  @override
  Widget build(BuildContext context) {
    final sw = screenW(context), sh = screenH(context);
    return animate((_) {
      final t = p.value;
      final pos = _path(t, sw, sh);
      final ahead = _path((t + 0.01).clamp(0.0, 1.0), sw, sh);
      // Bank toward the direction of travel.
      final heading = math.atan2(ahead.dy - pos.dy, ahead.dx - pos.dx) * 180 / math.pi;
      final bank = heading.clamp(-70.0, 70.0) * 0.6;
      // Antennae lag: compare with a slightly earlier heading.
      final behind = _path((t - 0.03).clamp(0.0, 1.0), sw, sh);
      final prevHeading = math.atan2(pos.dy - behind.dy, pos.dx - behind.dx) * 180 / math.pi;
      final antennaLag = (prevHeading - heading).clamp(-30.0, 30.0);
      final f = flap.value;

      // Sparkle trail: samples of the recent path, fading and shrinking.
      final trail = <Widget>[
        for (var i = 1; i <= 7; i++)
          if (t - i * 0.018 > 0)
            () {
              final q = _path(t - i * 0.018, sw, sh);
              final s = 6.0 - i * 0.6;
              return Box(
                left: q.dx + 8 - s / 2,
                top: q.dy + 25 - s / 2,
                w: s,
                h: s,
                r: s,
                color: Pal.gold,
                opacity: (1 - i / 8) * 0.8,
              );
            }(),
      ];

      Widget wing(double left, double base, double dir) => Box(
            left: left,
            top: 1,
            w: 22,
            h: 13,
            r: 8,
            color: Pal.wing,
            bw: 1.5,
            deg: base + dir * f * 48,
          );
      // Motion blur: faint copies of the wings at the flap extremes.
      Widget ghost(double left, double base, double dir, double at) => Box(
            left: left,
            top: 1,
            w: 22,
            h: 13,
            r: 8,
            color: const Color(0x33CEEAF5),
            deg: base + dir * at * 48,
          );

      return DelightLayer(children: [
        ...trail,
        Box(left: 0, top: 0, w: 62, h: 46, dx: pos.dx, dy: pos.dy, deg: bank, children: [
          ghost(14, -16, -1, 1 - f),
          ghost(26, 16, 1, 1 - f),
          wing(14, -16, -1),
          wing(26, 16, 1),
          const Box(left: 3, top: 21, w: 9, h: 6, color: Pal.ink, radius: BorderRadius.horizontal(right: Radius.circular(3))),
          // Body breathes a touch with the wingbeat.
          Box(left: 9, top: 13, w: 36, h: 24, r: 12, color: Pal.yellow, bw: 2, clip: true, scaleY: 1 + f * 0.04, children: const [
            Box(left: 9, top: 0, w: 6, h: 24, color: Pal.ink),
            Box(left: 21, top: 0, w: 6, h: 24, color: Pal.ink),
          ]),
          const Box(left: 41, top: 15, w: 16, h: 16, r: 8, color: Color(0xFF23221F), bw: 2),
          Box(left: 52, top: 7, w: 2, h: 9, color: Pal.ink, deg: 28 + antennaLag, origin: Alignment.bottomCenter),
          Box(left: 55, top: 12, w: 4, h: 4, r: 2, color: Pal.ink, dx: math.sin(rad(antennaLag)) * 3),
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
