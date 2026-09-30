// First-run coach-mark tour: port of lib/tour.tsx. The overlay itself is
// widgets/tour_overlay.dart; targets register with [TourTarget].

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'storage.dart';

class TourStep {
  const TourStep(this.id, this.route, this.target, this.titleKey, this.bodyKey);
  final String id;

  /// The screen this step lives on; the overlay navigates there first.
  final String route;

  /// A [TourTarget] id to spotlight, or null for a centred card.
  final String? target;
  final String titleKey, bodyKey;
}

/// Deliberately short: home cards, the "+" button, the market, orders and
/// language. Everything else is discoverable from those.
const kTourSteps = <TourStep>[
  TourStep('welcome', '/', null, 'tour.welcomeTitle', 'tour.welcomeBody'),
  TourStep('services', '/', 'services', 'tour.servicesTitle', 'tour.servicesBody'),
  TourStep('ai', '/', 'ai', 'tour.aiTitle', 'tour.aiBody'),
  TourStep('nearby', '/', 'nearby', 'tour.nearbyTitle', 'tour.nearbyBody'),
  TourStep('messages', '/', 'messages', 'tour.messagesTitle', 'tour.messagesBody'),
  TourStep('create', '/', 'create', 'tour.createTitle', 'tour.createBody'),
  TourStep('discoverSearch', '/discover', 'discover.search', 'tour.discoverTitle', 'tour.discoverBody'),
  TourStep('orders', '/bookings', 'bookings.filters', 'tour.ordersTitle', 'tour.ordersBody'),
  TourStep('language', '/profile', 'profile.language', 'tour.languageTitle', 'tour.languageBody'),
  TourStep('done', '/', null, 'tour.doneTitle', 'tour.doneBody'),
];

/// First-run state: the post-sign-up intro replay and the coach-mark tour.
class TourState {
  const TourState({this.welcomePending = false, this.stepIndex = -1, this.done});
  final bool welcomePending;
  final int stepIndex;
  final bool? done;
  bool get running => stepIndex >= 0;
  TourStep? get step => running ? kTourSteps[stepIndex] : null;
}

class TourController extends Notifier<TourState> {
  @override
  TourState build() {
    SecureStore.instance.get(StoreKeys.tourDone).then((v) => state = TourState(welcomePending: state.welcomePending, stepIndex: state.stepIndex, done: v == '1'));
    return const TourState();
  }

  /// Arm a fresh account: replay the intro slides first when asked.
  void beginWelcome({required bool replayIntro}) {
    state = TourState(welcomePending: replayIntro, stepIndex: -1, done: false);
    SecureStore.instance.set(StoreKeys.tourDone, '0');
  }

  void endWelcome() => state = TourState(welcomePending: false, stepIndex: state.stepIndex, done: state.done);

  /// Start (or replay) from the first step, ignoring the saved flag.
  void start() => state = TourState(welcomePending: false, stepIndex: 0, done: state.done);

  void next() {
    if (!state.running) return;
    if (state.stepIndex >= kTourSteps.length - 1) {
      finish();
    } else {
      state = TourState(welcomePending: state.welcomePending, stepIndex: state.stepIndex + 1, done: state.done);
    }
  }

  void skip() => finish();

  void finish() {
    state = const TourState(done: true);
    SecureStore.instance.set(StoreKeys.tourDone, '1');
  }

  /// Signed out: tear the tour down so it never floats over the login screens.
  void reset() => state = const TourState();
}

final tourProvider = NotifierProvider<TourController, TourState>(TourController.new);

/// Registry of on-screen spotlight targets, by id.
abstract final class TourTargets {
  static final Map<String, GlobalKey> _keys = {};
  static GlobalKey? of(String id) => _keys[id];
}

/// Wrap any widget to make it a spotlight target for the tour step with [id].
class TourTarget extends StatefulWidget {
  const TourTarget({super.key, required this.id, required this.child});
  final String id;
  final Widget child;
  @override
  State<TourTarget> createState() => _TourTargetState();
}

class _TourTargetState extends State<TourTarget> {
  final _key = GlobalKey();

  @override
  void initState() {
    super.initState();
    TourTargets._keys[widget.id] = _key;
  }

  @override
  void dispose() {
    // Only drop it if a newer registration hasn't replaced it.
    if (TourTargets._keys[widget.id] == _key) TourTargets._keys.remove(widget.id);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => KeyedSubtree(key: _key, child: widget.child);
}
