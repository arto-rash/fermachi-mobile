// End-to-end smoke test on a device or simulator, against a local API:
//   flutter test integration_test/smoke_test.dart -d <device> \
//     --dart-define-from-file=env/web.local.json
// Signs in as the demo farmer (Üzv 2), then Əsas → "Traktor çağır" → the
// one-screen order → Göndər → the new job, waiting for offers.

import 'package:fermachi/app/router.dart';
import 'package:fermachi/core/auth.dart';
import 'package:fermachi/core/i18n/i18n_runtime.dart';
import 'package:fermachi/core/i18n/locale.dart';
import 'package:fermachi/features/auth/login_screen.dart';
import 'package:fermachi/features/auth/onboarding_screen.dart';
import 'package:fermachi/features/auth/register_screen.dart';
import 'package:fermachi/features/home/home_screen.dart';
import 'package:fermachi/features/tractor/tractor_job_screens.dart';
import 'package:fermachi/features/tractor/tractor_order_screen.dart';
import 'package:fermachi/main.dart' as app;
import 'package:fermachi/widgets/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// The app never "settles" (badge polls, animations): pump until [f] shows.
Future<void> pumpUntil(WidgetTester tester, Finder f, {Duration timeout = const Duration(seconds: 30)}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 200));
    if (f.evaluate().isNotEmpty) return;
  }
  throw TestFailure('Timed out waiting for $f');
}

Future<void> shot(WidgetTester tester, String name) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
  // ignore: avoid_print
  print('SHOT:$name');
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Əsas → Traktor çağır → one screen → the job', (tester) async {
    await app.main();
    final t = translationsFor(AppLocale.az);
    await pumpUntil(tester, find.byWidgetPredicate((w) => w is OnboardingScreen || w is LoginScreen || w is HomeScreen));
    ProviderContainer container() => ProviderScope.containerOf(tester.element(find.byType(MaterialApp).first));

    // Start as the farmer.
    if (find.byType(HomeScreen).evaluate().isNotEmpty) {
      await container().read(authProvider.notifier).signOut();
      await pumpUntil(tester, find.byWidgetPredicate((w) => w is OnboardingScreen || w is LoginScreen || w is RegisterScreen));
    }
    if (find.byType(OnboardingScreen).evaluate().isNotEmpty) {
      await tester.tap(find.text(t.onboarding.skip));
      await pumpUntil(tester, find.byType(RegisterScreen));
    }
    if (find.byType(RegisterScreen).evaluate().isNotEmpty) {
      await tester.tap(find.text(t.auth.signIn).last);
      await pumpUntil(tester, find.byType(LoginScreen));
    }
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), '501000002');
    await tester.enterText(fields.at(1), 'password');
    await tester.tap(find.byType(AppButton).first);
    await pumpUntil(tester, find.byType(HomeScreen));

    // No marketplace anywhere on Əsas.
    expect(find.text(t.tabs.discover), findsNothing);
    expect(find.text(t.home.newListings), findsNothing);

    // The one button.
    await pumpUntil(tester, find.text(t.kiss.orderCta));
    await tester.tap(find.text(t.kiss.orderCta).first);
    await pumpUntil(tester, find.byType(TractorOrderScreen));
    await pumpUntil(tester, find.text(t.kiss.whatNeeded));
    await tester.pump(const Duration(milliseconds: 600));
    // Work picked (the first), farm and area from the farm, this week: send.
    expect(find.text(t.kiss.thisWeek), findsOneWidget);
    await shot(tester, 'smoke-order');
    await tester.tap(find.textContaining(t.kiss.send).last);
    await shot(tester, 'smoke-sent');
    await pumpUntil(tester, find.byType(TractorJobScreen));
    await pumpUntil(tester, find.text(t.kiss.waitingOffers));

    // The market's old paths land home.
    container().read(routerProvider).go('/bazar');
    await pumpUntil(tester, find.byType(HomeScreen));
  });
}
