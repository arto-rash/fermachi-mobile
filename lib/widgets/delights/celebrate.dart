// Celebrations on real wins: order placed, listing published, payment done,
// auction won. A success flow calls `celebrate('Name')` and usually navigates
// away right after, so the delight plays in a root layer above every screen.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'pool.dart';

/// What to play for each kind of win.
abstract final class Wins {
  static const orderPlaced = 'TractorDriveBy';
  static const listingPublished = 'SunflowerGrow';
  static const paymentDone = 'Sun';
  static const auctionWon = 'LeafBurst';
}

final _playing = ValueNotifier<(int, DelightEntry)?>(null);
var _runs = 0;

/// Plays the delight [name] once over the whole app, with a success haptic.
void celebrate(String name) {
  final d = delightNamed(name);
  if (d == null) return;
  HapticFeedback.mediumImpact();
  _playing.value = (++_runs, d);
}

/// Mount once near the app root, above the router. Never takes touches.
class CelebrationLayer extends StatelessWidget {
  const CelebrationLayer({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _playing,
    builder: (context, current, _) {
      if (current == null) return const SizedBox.shrink();
      final (run, d) = current;
      // "Reduce motion": skip the show (and let the next win play normally).
      if (MediaQuery.disableAnimationsOf(context)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_playing.value?.$1 == run) _playing.value = null;
        });
        return const SizedBox.shrink();
      }
      // Its own layer, invisible to screen readers: decoration only.
      return IgnorePointer(
        child: RepaintBoundary(
          child: ExcludeSemantics(
            child: KeyedSubtree(
          key: ValueKey(run),
          child: d.build(
            onDone: () {
              if (_playing.value?.$1 == run) _playing.value = null;
            },
          ),
            ),
          ),
        ),
      );
    },
  );
}
