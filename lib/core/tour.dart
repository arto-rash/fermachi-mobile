// First-run coach-mark tour: port of lib/tour.tsx. The overlay itself is
// widgets/tour_overlay.dart; targets register with [TourTarget].

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'storage.dart';
import '../app/routes.dart';

/// Something the tour does on a step besides navigating.
enum TourAction { none, servicesSheet }

class TourStep {
  const TourStep(this.id, this.route, this.target, this.titleKey, this.bodyKey, {this.optional = false, this.action = TourAction.none});
  final String id;

  /// The screen this step lives on; the overlay navigates there first.
  final String route;

  /// A [TourTarget] id to spotlight, or null for a centred card.
  final String? target;
  final String titleKey, bodyKey;

  /// Skipped silently when its target isn't on screen (weather without
  /// location, no WhatsApp number, an empty marketplace).
  final bool optional;

  /// [TourAction.servicesSheet]: the "+" menu is held open for this step.
  final TourAction action;
}

// Home steps carry ?browse=1 so an admin isn't bounced to the console.
const _home = Routes.browse;

TourStep _s(String id, String route, String? target, String key, {bool optional = false, TourAction action = TourAction.none}) =>
    TourStep(id, route, target, 'tour.${key}Title', 'tour.${key}Body', optional: optional, action: action);

/// The whole app, short (KISS): Əsas and its main button, the bell, the
/// three other tabs, then language and support in Profil.
/// MARKET (disabled): the marketplace steps (search, shelves, listing cards,
/// near-me, the "+" menu, my listings, open requests) are gone with it.
final kTourSteps = <TourStep>[
  _s('welcome', _home, null, 'welcome'),
  _s('home', _home, 'home.main', 'home', optional: true),
  _s('notifications', _home, 'notifications', 'notifications', optional: true),
  _s('orders', Routes.bookings, 'tab.1', 'orders'),
  _s('messages', Routes.messages, 'tab.2', 'messages'),
  _s('language', Routes.profile, 'profile.language', 'language'),
  _s('support', Routes.profile, 'profile.support', 'support'),
  _s('done', _home, null, 'done'),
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
    final done = Prefs.get(StoreKeys.tourDone);
    if (done != null) return TourState(done: done == '1');
    return const TourState();
  }

  /// Arm a fresh account: replay the intro slides first when asked, then the
  /// tour starts by itself (once; it can be replayed from Profile).
  void beginWelcome({required bool replayIntro}) {
    state = TourState(welcomePending: replayIntro, stepIndex: replayIntro ? -1 : 0, done: false);
    Prefs.set(StoreKeys.tourDone, '0');
  }

  /// The intro slides ended: start the tour unless it was already completed.
  void endWelcome() => state = TourState(welcomePending: false, stepIndex: state.done == true ? state.stepIndex : 0, done: state.done);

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
    Prefs.set(StoreKeys.tourDone, '1');
  }

  /// Signed out: tear the tour down so it never floats over the login screens.
  void reset() => state = const TourState();
}

final tourProvider = NotifierProvider<TourController, TourState>(TourController.new);

/// Registry of on-screen spotlight targets, by id. Several widgets can carry
/// the same id at once (every tab has its own header; offstage tabs stay
/// mounted), so it keeps them all and hands out the one the user can see.
abstract final class TourTargets {
  static final Map<String, List<GlobalKey>> _keys = {};

  /// The registration of [id] that is on the current route and onstage.
  static GlobalKey? of(String id) {
    final list = _keys[id];
    if (list == null) return null;
    for (final key in list.reversed) {
      final ctx = key.currentContext;
      if (ctx == null || !ctx.mounted) continue;
      if (ModalRoute.of(ctx)?.isCurrent == false) continue; // under a pushed page
      if (!TickerMode.valuesOf(ctx).enabled) continue; // an offstage tab
      final box = ctx.findRenderObject();
      if (box is RenderBox && box.attached && box.hasSize && !box.size.isEmpty) return key;
    }
    return null;
  }

  static void _add(String id, GlobalKey key) => (_keys[id] ??= []).add(key);
  static void _remove(String id, GlobalKey key) {
    _keys[id]?.remove(key);
    if (_keys[id]?.isEmpty ?? false) _keys.remove(id);
  }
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
    TourTargets._add(widget.id, _key);
  }

  @override
  void didUpdateWidget(covariant TourTarget old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id) {
      TourTargets._remove(old.id, _key);
      TourTargets._add(widget.id, _key);
    }
  }

  @override
  void dispose() {
    TourTargets._remove(widget.id, _key);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => KeyedSubtree(key: _key, child: widget.child);
}
