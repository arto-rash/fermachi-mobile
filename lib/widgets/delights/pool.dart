// The celebration pool (RN DELIGHT_POOL in components/Delights.tsx): what the
// boot screen, the ambient layer and the admin demo panel draw from.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'core.dart';
import 'group_a.dart';
import 'group_b.dart';
import 'group_c.dart';
import 'heroes.dart';

class DelightEntry {
  const DelightEntry(this.name, this.build, {this.shotsAt = const [300, 1200, 2200]});
  final String name;
  final Widget Function({VoidCallback? onDone}) build;

  /// Moments (ms) the screenshot test captures.
  final List<int> shotsAt;
}

final List<DelightEntry> kCoreDelights = [
  DelightEntry('TractorDriveBy', ({onDone}) => TractorDriveBy(onDone: onDone), shotsAt: const [250, 900, 1450, 1650, 2400]),
  DelightEntry('Bee', ({onDone}) => Bee(onDone: onDone), shotsAt: const [600, 1200, 1450, 1700, 2300]),
  DelightEntry('Sun', ({onDone}) => Sun(onDone: onDone), shotsAt: const [200, 1200]),
  DelightEntry('WateringCan', ({onDone}) => WateringCan(onDone: onDone), shotsAt: const [1000, 1800, 2200, 2600]),
  DelightEntry('Ladybug', ({onDone}) => Ladybug(onDone: onDone), shotsAt: const [1000, 1800, 2200, 2600]),
  DelightEntry('SunflowerGrow', ({onDone}) => SunflowerGrow(onDone: onDone), shotsAt: const [1000, 1800, 2200, 2600]),
];

/// Everything, in RN pool order where it matters little: picks are random.
final List<DelightEntry> kDelightPool = [...kCoreDelights, ...kGroupA, ...kGroupB, ...kGroupC];

DelightEntry? delightNamed(String name) {
  for (final d in kDelightPool) {
    if (d.name == name) return d;
  }
  return null;
}

/// One random delight, then done (RN RandomCelebration).
class RandomCelebration extends StatefulWidget {
  const RandomCelebration({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  State<RandomCelebration> createState() => _RandomCelebrationState();
}

class _RandomCelebrationState extends State<RandomCelebration> {
  late final DelightEntry _pick = kDelightPool[math.Random().nextInt(kDelightPool.length)];
  @override
  Widget build(BuildContext context) => _pick.build(onDone: widget.onDone);
}
