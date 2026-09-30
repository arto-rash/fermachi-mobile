// End-to-end smoke test on a device or simulator, against a local API:
//   flutter test integration_test/smoke_test.dart -d <device> \
//     --dart-define-from-file=env/web.local.json
// Signs in as the demo member if needed, then Home → a listing → its order form.

import 'package:fermachi/core/i18n/i18n_runtime.dart';
import 'package:fermachi/core/i18n/locale.dart';
import 'package:fermachi/features/auth/login_screen.dart';
import 'package:fermachi/features/auth/onboarding_screen.dart';
import 'package:fermachi/features/auth/register_screen.dart';
import 'package:fermachi/features/book/book_screen.dart';
import 'package:fermachi/features/home/home_screen.dart';
import 'package:fermachi/features/listing/listing_detail_screen.dart';
import 'package:fermachi/main.dart' as app;
import 'package:fermachi/widgets/cards.dart';
import 'package:fermachi/widgets/ui.dart';
import 'package:flutter/material.dart';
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

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('home → listing → order form', (tester) async {
    await app.main();
    final t = translationsFor(AppLocale.az);
    await pumpUntil(tester, find.byWidgetPredicate((w) => w is OnboardingScreen || w is LoginScreen || w is HomeScreen));

    // A fresh install: skip the intro, then from sign-up go to sign-in.
    if (find.byType(OnboardingScreen).evaluate().isNotEmpty) {
      await tester.tap(find.text(t.onboarding.skip));
      await pumpUntil(tester, find.byType(RegisterScreen));
      await tester.tap(find.text(t.auth.signIn).last);
      await pumpUntil(tester, find.byType(LoginScreen));
    }

    if (find.byType(LoginScreen).evaluate().isNotEmpty) {
      final fields = find.byType(EditableText);
      await tester.enterText(fields.at(0), '501000003');
      await tester.enterText(fields.at(1), 'password');
      await tester.tap(find.byType(AppButton).first);
      await pumpUntil(tester, find.byType(HomeScreen));
    }

    // The grid is below Home's header (and built lazily): scroll to it.
    final homeScroll = find.descendant(of: find.byType(HomeScreen), matching: find.byType(CustomScrollView));
    await pumpUntil(tester, homeScroll);
    final cards = find.byType(ListingGridCard);
    for (var i = 0; i < 20 && cards.evaluate().isEmpty; i++) {
      await tester.drag(homeScroll.first, const Offset(0, -300));
      await tester.pump(const Duration(milliseconds: 300));
    }
    await tester.drag(homeScroll.first, const Offset(0, -200));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(cards.first);
    await pumpUntil(tester, find.byType(ListingDetailScreen));

    // The order / request button at the bottom of the listing.
    await pumpUntil(tester, find.descendant(of: find.byType(ListingDetailScreen), matching: find.byType(AppButton)));
    await tester.tap(find.descendant(of: find.byType(ListingDetailScreen), matching: find.byType(AppButton)).last);
    await pumpUntil(tester, find.byType(BookScreen));
  });
}
