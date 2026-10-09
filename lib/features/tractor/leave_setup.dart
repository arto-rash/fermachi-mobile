// Leaving the owner/operator setup for home. A brand-new account skipped the
// welcome tour to finish this setup first, so the tour starts now (once).

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/storage.dart';
import '../../core/tour.dart';

void leaveSetup(BuildContext context, WidgetRef ref) {
  if (Prefs.get(StoreKeys.tourDone) == null) ref.read(tourProvider.notifier).beginWelcome(replayIntro: false);
  context.go(Routes.home);
}
