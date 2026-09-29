import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'storage.dart';

/// First-launch walkthrough flag: null while loading, then true once done.
class OnboardingController extends Notifier<bool?> {
  @override
  bool? build() => null;

  Future<void> restore() async {
    state = await SecureStore.instance.get(StoreKeys.onboarded) == '1';
  }

  Future<void> complete() async {
    await SecureStore.instance.set(StoreKeys.onboarded, '1');
    state = true;
  }
}

final onboardingProvider = NotifierProvider<OnboardingController, bool?>(OnboardingController.new);

/// Whether the intro slides were shown this launch; sign-up replays them only
/// when they weren't.
bool introSeenThisSession = false;
