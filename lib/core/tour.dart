// First-run coach-mark tour: port of lib/tour.tsx. The overlay itself is
// widgets/tour_overlay.dart; targets register with [TourTarget].

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'storage.dart';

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
const _home = '/?browse=1';

TourStep _s(String id, String route, String? target, String key, {bool optional = false, TourAction action = TourAction.none}) =>
    TourStep(id, route, target, 'tour.${key}Title', 'tour.${key}Body', optional: optional, action: action);

/// The whole app in screen order: Home top to bottom, the header, the "+"
/// menu, then the other tabs.
final kTourSteps = <TourStep>[
  _s('welcome', _home, null, 'welcome'),
  _s('ai', _home, 'home.ai', 'ai'),
  _s('weather', _home, 'home.weather', 'weather', optional: true),
  _s('auctions', _home, 'home.auctions', 'auctions'),
  _s('news', _home, 'home.news', 'news', optional: true),
  _s('search', _home, 'home.search', 'search'),
  _s('nearMe', _home, 'home.nearMe', 'nearMe'),
  _s('shelves', _home, 'home.shelves', 'shelves'),
  _s('card', _home, 'home.firstCard', 'card', optional: true),
  _s('messages', _home, 'messages', 'messages'),
  _s('notifications', _home, 'notifications', 'notifications'),
  _s('whatsapp', _home, 'whatsapp', 'whatsapp', optional: true),
  _s('create', _home, 'create', 'create'),
  _s('servicesCreate', _home, 'services.create', 'servicesCreate', action: TourAction.servicesSheet),
  _s('servicesMore', _home, 'services.more', 'servicesMore', action: TourAction.servicesSheet),
  _s('listings', '/listings', 'listings.add', 'listings'),
  _s('requests', '/bookings', 'bookings.requests', 'requests'),
  _s('orders', '/bookings', 'bookings.filters', 'orders'),
  _s('language', '/profile', 'profile.language', 'language'),
  _s('profileLinks', '/profile', 'profile.links', 'profileLinks'),
  _s('support', '/profile', 'profile.support', 'support'),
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
    SecureStore.instance.get(StoreKeys.tourDone).then((v) => state = TourState(welcomePending: state.welcomePending, stepIndex: state.stepIndex, done: v == '1'));
    return const TourState();
  }

  /// Arm a fresh account: replay the intro slides first when asked, then the
  /// tour starts by itself (once; it can be replayed from Profile).
  void beginWelcome({required bool replayIntro}) {
    state = TourState(welcomePending: replayIntro, stepIndex: replayIntro ? -1 : 0, done: false);
    SecureStore.instance.set(StoreKeys.tourDone, '0');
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
    SecureStore.instance.set(StoreKeys.tourDone, '1');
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
