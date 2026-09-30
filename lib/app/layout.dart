import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Window size classes (Material 3): phones are compact; tablets and wide
/// windows get the rail, more grid columns and centred reading widths.
extension WindowSize on BuildContext {
  double get _w => MediaQuery.sizeOf(this).width;

  /// ≥ 600: tablet portrait, big foldables, landscape phones.
  bool get isWide => _w >= 600;

  /// ≥ 840: tablet landscape, desktop-size windows.
  bool get isExpanded => _w >= 840;
}

/// Comfortable reading/form width on wide screens.
const kMaxContentWidth = 720.0;

/// Centres [child] at [maxWidth] (no effect on phones, which are narrower).
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.maxWidth = kMaxContentWidth});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
      );
}

/// A card grid for [width]: two columns on a phone, as many ≥[target]-wide
/// columns as fit on a tablet. [extentFor] turns the cell width into the
/// card's height.
SliverGridDelegate cardGrid(double width, {required double Function(double cell) extentFor, double spacing = 12, double target = 220}) {
  final count = math.max(2, ((width + spacing) / (target + spacing)).floor());
  final cell = (width - spacing * (count - 1)) / count;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: count,
    mainAxisSpacing: spacing,
    crossAxisSpacing: spacing,
    mainAxisExtent: extentFor(cell),
  );
}
