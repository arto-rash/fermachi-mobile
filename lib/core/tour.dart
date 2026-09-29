import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'storage.dart';

/// First-run state: the post-sign-up intro replay and the coach-mark tour.
/// (The spotlight overlay itself is ported in phase 3; the state is here so
/// sign-up can arm it exactly like the RN TourProvider.)
class TourState {
  const TourState({this.welcomePending = false, this.stepIndex = -1, this.done});
  final bool welcomePending;
  final int stepIndex;
  final bool? done;
  bool get running => stepIndex >= 0;
}

class TourController extends Notifier<TourState> {
  @override
  TourState build() {
    SecureStore.instance.get(StoreKeys.tourDone).then((v) => state = TourState(welcomePending: state.welcomePending, stepIndex: state.stepIndex, done: v == '1'));
    return const TourState();
  }

  /// Arm a fresh account: replay the intro slides first when asked.
  void beginWelcome({required bool replayIntro}) =>
      state = TourState(welcomePending: replayIntro, stepIndex: -1, done: false);

  void endWelcome() => state = TourState(welcomePending: false, stepIndex: state.stepIndex, done: state.done);

  void start() => state = TourState(welcomePending: false, stepIndex: 0, done: state.done);

  void finish() {
    state = const TourState(done: true);
    SecureStore.instance.set(StoreKeys.tourDone, '1');
  }

  void reset() => state = const TourState();
}

final tourProvider = NotifierProvider<TourController, TourState>(TourController.new);
