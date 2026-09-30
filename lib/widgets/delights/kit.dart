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
    if (clip && br != null) inner = ClipRRect(borderRadius: br, child: inner);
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

/// Full-screen, touch-through layer every delight renders into.
class DelightLayer extends StatelessWidget {
  const DelightLayer({super.key, required this.children, this.alignment = AlignmentDirectional.topStart});
  final List<Widget> children;
  final AlignmentGeometry alignment;
  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: SizedBox.expand(child: Stack(clipBehavior: Clip.none, alignment: alignment, children: children)),
      );
}
