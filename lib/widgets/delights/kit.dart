// The toolkit the farm "delights" are drawn with: a thin mirror of how the RN
// app builds them (components/Delights.tsx): absolutely positioned Views with a
// border, a radius and an optional clip, animated by a few Reanimated timelines
// through `interpolate`. Keeping the same shape here lets every delight port
// close to line for line.
//
// RN → Flutter cheatsheet:
//   <View style={{position:'absolute', left, top, width, height, backgroundColor,
//                 borderWidth, borderColor, borderRadius, overflow:'hidden'}}>
//                                           → Box(left:, top:, w:, h:, color:, bw:, bc:, r:, clip: true, children: [...])
//   transform: [{translateX}, {translateY}, {rotate: 'Ndeg'}, {scale}]
//                                           → Box(dx:, dy:, deg:, scale:)   (about the box centre, like RN)
//   useSharedValue + withTiming(1, {duration, easing}, onDone)
//                                           → final p = once(ms, curve: ..., onDone: widget.onDone);
//   withRepeat(withTiming(1, {duration}), -1, true/false)
//                                           → loop(ms, reverse: true/false)
//   setTimeout(fn, ms)                      → after(ms, fn)
//   interpolate(v, [a, b], [c, d])          → interp(v, const [a, b], const [c, d])
//   withTiming(x, {duration}) with NO easing → Curves.easeInOutQuad (Reanimated's default)
//   Easing.inOut(Easing.quad)               → Curves.easeInOutQuad
//   Easing.out(Easing.back(s))              → BackOut(s)
//   Dimensions.get('window')                → screenW(context) / screenH(context)
//
// Motion helpers (animation principles, used on top of the RN drawings):
//   GroundShadow(...)        soft ellipse under a flyer; shrinks and fades with altitude
//   squash(v)                squash & stretch factors for an impact/pop value
//   Spring / SpringOut       overshooting settle (follow-through)
//   seq(t, [...keyframes])   piecewise keyframes over one 0..1 timeline
//   Particles(...)           deterministic particles (puffs, drops, sparkles)

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

typedef DelightBuilder = Widget Function({Key? key, VoidCallback? onDone});

/// Shared palette ("hand-drawn paper").
abstract final class Pal {
  static const ink = Color(0xFF2B2A26);
  static const paper = Color(0xFFFBF7EC);
  static const yellow = Color(0xFFF4C430);
  static const gold = Color(0xFFF3B829);
  static const leaf = Color(0xFF5FB83D);
  static const wing = Color(0xE6CEEAF5); // rgba(206,234,245,0.9)
}

double screenW(BuildContext c) => MediaQuery.sizeOf(c).width;
double screenH(BuildContext c) => MediaQuery.sizeOf(c).height;

/// Reanimated `interpolate`, extending past the ends by default like RN.
double interp(double v, List<double> input, List<double> output, {bool clamp = false}) {
  assert(input.length == output.length && input.length >= 2);
  if (clamp) v = v.clamp(input.first, input.last);
  var i = 0;
  while (i < input.length - 2 && v > input[i + 1]) {
    i++;
  }
  final a = input[i], b = input[i + 1];
  final t = b == a ? 0.0 : (v - a) / (b - a);
  return output[i] + (output[i + 1] - output[i]) * t;
}

double rad(double deg) => deg * math.pi / 180;

/// RN `Easing.out(Easing.back(s))`: overshoot then settle.
class BackOut extends Curve {
  const BackOut([this.s = 1.70158]);
  final double s;
  @override
  double transformInternal(double t) {
    final u = t - 1;
    return u * u * ((s + 1) * u + s) + 1;
  }
}

/// RN `Easing.in(Easing.back(s))`.
class BackIn extends Curve {
  const BackIn([this.s = 1.70158]);
  final double s;
  @override
  double transformInternal(double t) => t * t * ((s + 1) * t - s);
}

/// A timeline: 0→1 (optionally looping). `.value` is the eased value.
class Timeline {
  Timeline._(this._c, this._curve, {this.bounded = true});
  final AnimationController _c;
  final Curve _curve;

  /// Manual timelines are unbounded so an overshooting curve (BackOut) can go
  /// past its target, as in Reanimated.
  final bool bounded;
  double get value => bounded ? _curve.transform(_c.value.clamp(0.0, 1.0)) : _c.value;
  double get raw => _c.value;

  /// Animate to [target] over [ms] (RN `withTiming(target)` on a shared value).
  TickerFuture to(double target, int ms, {Curve curve = Curves.linear}) =>
      _c.animateTo(target, duration: Duration(milliseconds: ms), curve: curve);
}

/// Mix into a delight's State to get RN-style timelines that dispose themselves.
mixin DelightScene<T extends StatefulWidget> on State<T>, TickerProviderStateMixin<T> {
  final List<AnimationController> _controllers = [];
  final List<Timer> _timers = [];
  final _ticks = _Ticks();
  bool _done = false;

  /// Fires on every frame of every timeline, including ones created lazily
  /// (`late final` fields first read inside build).
  Listenable get ticks => _ticks;

  AnimationController _make(int ms) {
    final c = AnimationController(vsync: this, duration: Duration(milliseconds: ms))..addListener(_ticks.tick);
    _controllers.add(c);
    return c;
  }

  /// One pass 0→1 (with a start [delay]); [onDone] runs once it finishes.
  Timeline once(int ms, {Curve curve = Curves.linear, int delay = 0, VoidCallback? onDone}) {
    final c = _make(ms);
    void start() => c.forward().whenComplete(() {
          if (mounted && c.isCompleted) onDone?.call();
        });
    delay > 0 ? after(delay, start) : start();
    return Timeline._(c, curve);
  }

  /// Loops 0→1 forever; `reverse` ping-pongs (RN `withRepeat(..., -1, true)`).
  Timeline loop(int ms, {Curve curve = Curves.linear, bool reverse = false, int delay = 0}) {
    final c = _make(ms);
    void start() => c.repeat(reverse: reverse);
    delay > 0 ? after(delay, start) : start();
    return Timeline._(c, curve);
  }

  /// A value you drive by hand (RN shared value animated in steps): starts at
  /// [initial]. Unbounded, so `.to(1, ms, curve: BackOut())` overshoots.
  Timeline manual({double initial = 0}) {
    final c = AnimationController.unbounded(vsync: this, value: initial)..addListener(_ticks.tick);
    _controllers.add(c);
    return Timeline._(c, Curves.linear, bounded: false);
  }

  void after(int ms, VoidCallback fn) => _timers.add(Timer(Duration(milliseconds: ms), () {
        if (mounted) fn();
      }));

  /// Call the delight's onDone exactly once.
  void finish(VoidCallback? onDone) {
    if (_done) return;
    _done = true;
    onDone?.call();
  }

  /// Rebuild on every frame of any timeline.
  Widget animate(Widget Function(BuildContext) build) => AnimatedBuilder(animation: ticks, builder: (c, _) => build(c));

  @override
  void dispose() {
    _ticks.dispose();
    for (final t in _timers) {
      t.cancel();
    }
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }
}

class _Ticks extends ChangeNotifier {
  void tick() => notifyListeners();
}

/// An absolutely positioned RN-style View: box with fill, border, radius,
/// optional clip, children, and a transform about its centre.
class Box extends StatelessWidget {
  const Box({
    super.key,
    this.left,
    this.top,
    this.right,
    this.bottom,
    required this.w,
    required this.h,
    this.color,
    this.bw = 0,
    this.bc = Pal.ink,
    this.r,
    this.radius,
    this.clip = false,
    this.children = const [],
    this.dx = 0,
    this.dy = 0,
    this.deg = 0,
    this.scale = 1,
    this.scaleX = 1,
    this.scaleY = 1,
    this.opacity = 1,
    this.origin = Alignment.center,
    this.center = false,
    this.shadow,
  });

  final double? left, top, right, bottom;
  final double w, h;
  final Color? color;

  /// Border width / colour.
  final double bw;
  final Color bc;

  /// Uniform corner radius, or per-corner [radius].
  final double? r;
  final BorderRadius? radius;
  final bool clip;
  final List<Widget> children;

  /// Transform, applied about [origin] (RN: the centre).
  final double dx, dy, deg, scale, scaleX, scaleY, opacity;
  final Alignment origin;

  /// Centre the children (RN alignItems/justifyContent: 'center').
  final bool center;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    final br = radius ?? (r != null ? BorderRadius.circular(r!) : null);
    Widget inner = children.isEmpty
        ? const SizedBox.expand()
        : Stack(clipBehavior: clip ? Clip.hardEdge : Clip.none, alignment: center ? Alignment.center : AlignmentDirectional.topStart, children: children);
    // Always clip explicitly: a Stack only clips when its layout overflows, and
    // children moved by a transform never count, so they would escape.
    if (clip) inner = br != null ? ClipRRect(borderRadius: br, child: inner) : ClipRect(child: inner);
    Widget box = Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: color,
        borderRadius: br,
        border: bw > 0 ? Border.all(color: bc, width: bw) : null,
        boxShadow: shadow,
      ),
      child: inner,
    );
    if (dx != 0 || dy != 0 || deg != 0 || scale != 1 || scaleX != 1 || scaleY != 1) {
      box = Transform(
        alignment: origin,
        transform: Matrix4.identity()
          ..translateByDouble(dx, dy, 0, 1)
          ..rotateZ(rad(deg))
          ..scaleByDouble(scale * scaleX, scale * scaleY, 1, 1),
        child: box,
      );
    }
    if (opacity < 1) box = Opacity(opacity: opacity.clamp(0.0, 1.0), child: box);
    if (left == null && top == null && right == null && bottom == null) return box;
    return Positioned(left: left, top: top, right: right, bottom: bottom, child: box);
  }
}

/// Full-screen, touch-through layer every delight renders into. Inside a
/// [PokeScope] its drawn shapes take taps (everything else still passes
/// through), so an ambient critter can be poked.
class DelightLayer extends StatelessWidget {
  const DelightLayer({super.key, required this.children, this.alignment = AlignmentDirectional.topStart});
  final List<Widget> children;
  final AlignmentGeometry alignment;
  @override
  Widget build(BuildContext context) {
    final layer = SizedBox.expand(child: Stack(clipBehavior: Clip.none, alignment: alignment, children: children));
    return PokeScope.active(context) ? layer : IgnorePointer(child: layer);
  }
}

/// Marks a subtree whose delights may be tapped (see [DelightLayer]).
class PokeScope extends InheritedWidget {
  const PokeScope({super.key, required super.child});
  static bool active(BuildContext context) => context.dependOnInheritedWidgetOfExactType<PokeScope>() != null;
  @override
  bool updateShouldNotify(PokeScope oldWidget) => false;
}

/// A small flat heart (two lobes and a rotated square), ink-outlined.
class HeartShape extends StatelessWidget {
  const HeartShape({super.key, this.size = 14, this.color = const Color(0xFFE0584B)});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final s = size;
    return SizedBox(
      width: s,
      height: s,
      child: Stack(clipBehavior: Clip.none, children: [
        Box(left: s * 0.18, top: s * 0.3, w: s * 0.64, h: s * 0.64, color: color, deg: 45),
        Box(left: 0, top: 0.08 * s, w: s * 0.56, h: s * 0.56, r: s, color: color),
        Box(left: s * 0.44, top: 0.08 * s, w: s * 0.56, h: s * 0.56, r: s, color: color),
      ]),
    );
  }
}


// ---------------------------------------------------------------- Motion helpers

/// Keyframes over a single 0..1 timeline: `seq(t, [(0, 0), (0.3, 1.2), (1, 1)])`
/// eases between each pair with [curve] (default ease-in-out, like Reanimated).
double seq(double t, List<(double, double)> keys, {Curve curve = Curves.easeInOutQuad}) {
  if (t <= keys.first.$1) return keys.first.$2;
  for (var i = 0; i < keys.length - 1; i++) {
    final (t0, v0) = keys[i];
    final (t1, v1) = keys[i + 1];
    if (t <= t1) {
      final u = t1 == t0 ? 1.0 : (t - t0) / (t1 - t0);
      return v0 + (v1 - v0) * curve.transform(u.clamp(0.0, 1.0));
    }
  }
  return keys.last.$2;
}

/// A damped spring from 0 to 1: overshoots, rings a little, settles. Use it for
/// follow-through (wings, leaves, antennae, pops). [bounce] 0..1.
class SpringOut extends Curve {
  const SpringOut({this.bounce = 0.35, this.cycles = 2.2});
  final double bounce, cycles;
  @override
  double transformInternal(double t) {
    final decay = math.exp(-t * (6 - bounce * 4));
    return 1 - decay * math.cos(t * math.pi * 2 * cycles);
  }
}

/// Squash & stretch for an impact value `v` (0 = at rest, 1 = full impact):
/// wider and shorter, preserving volume. Returns (scaleX, scaleY).
(double, double) squash(double v, {double amount = 0.18}) {
  final sx = 1 + amount * v;
  return (sx, 1 / sx);
}

/// A soft shadow on the ground under something in the air. [altitude] 0 (on
/// the ground) .. 1 (high up) shrinks and fades it, which sells the height.
class GroundShadow extends StatelessWidget {
  const GroundShadow({super.key, this.left, this.top, this.bottom, required this.w, this.altitude = 0.5, this.dx = 0, this.opacity = 1});
  final double? left, top, bottom;
  final double w, altitude, dx, opacity;
  @override
  Widget build(BuildContext context) {
    final a = altitude.clamp(0.0, 1.0);
    final width = w * (1 - 0.45 * a);
    final alpha = (0.14 * (1 - 0.7 * a) * opacity).clamp(0.0, 1.0);
    // An ellipse with a blurred edge, so it reads as shade, not a solid bar.
    return Box(
      left: left,
      top: top,
      bottom: bottom,
      w: width,
      h: width * 0.14,
      dx: dx + (w - width) / 2,
      r: width,
      color: Color.fromRGBO(20, 26, 20, alpha),
      shadow: [BoxShadow(color: Color.fromRGBO(20, 26, 20, alpha * 0.8), blurRadius: 6, spreadRadius: 1)],
    );
  }
}

/// One particle's shape: a filled circle (puffs, drops, sparkles).
class ParticleStyle {
  const ParticleStyle({required this.color, this.size = 8, this.grow = 0.6, this.border});
  final Color color;
  final double size;

  /// Size multiplier gained over the particle's life (puffs grow, drops don't).
  final double grow;
  final Color? border;
}

/// Deterministic particles: everything is a pure function of the elapsed time
/// [t] (seconds), so they render the same in tests and never drift. Each
/// particle i is emitted at `i * every` seconds from ([x], [y]) with a seeded
/// velocity, pulled by [gravity] (px/s²), and fades out over [life] seconds.
class Particles extends StatelessWidget {
  const Particles({
    super.key,
    required this.t,
    required this.x,
    required this.y,
    required this.style,
    this.count = 8,
    this.every = 0.12,
    this.life = 0.9,
    this.vx = const (-20, 20),
    this.vy = const (-40, -10),
    this.gravity = 0,
    this.seed = 1,
    this.until = double.infinity,
  });

  /// Seconds since the emitter started.
  final double t;

  /// Emitter origin (px, in the parent Box's coordinates).
  final double x, y;
  final ParticleStyle style;
  final int count;
  final double every, life, gravity;

  /// Velocity ranges in px/s.
  final (double, double) vx, vy;
  final int seed;

  /// Stop emitting after this many seconds (particles already out finish).
  final double until;

  @override
  Widget build(BuildContext context) {
    final rnd = math.Random(seed);
    final children = <Widget>[];
    final total = (until.isFinite ? math.min(count, (until / every).floor() + 1) : count);
    // Emit in waves so a long-running emitter keeps going: particle i reuses
    // its slot every count*every seconds.
    final period = count * every;
    for (var i = 0; i < total; i++) {
      final jx = vx.$1 + (vx.$2 - vx.$1) * rnd.nextDouble();
      final jy = vy.$1 + (vy.$2 - vy.$1) * rnd.nextDouble();
      final spin = rnd.nextDouble();
      var age = t - i * every;
      if (age < 0) continue;
      if (!until.isFinite && period > life) age = age % period;
      if (until.isFinite && i * every > until) continue;
      if (age > life) continue;
      final k = age / life;
      final px = x + jx * age;
      final py = y + jy * age + 0.5 * gravity * age * age;
      final size = style.size * (1 + style.grow * k) * (0.8 + 0.4 * spin);
      children.add(Box(
        left: px - size / 2,
        top: py - size / 2,
        w: size,
        h: size,
        r: size,
        color: style.color,
        bw: style.border != null ? 1.2 : 0,
        bc: style.border ?? Pal.ink,
        opacity: (1 - k) * (k < 0.1 ? k / 0.1 : 1),
      ));
    }
    return Stack(clipBehavior: Clip.none, children: children);
  }
}
