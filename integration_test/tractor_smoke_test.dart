// Tractor jobs walk-through on a simulator against a local API (switch on):
//   flutter test integration_test/tractor_smoke_test.dart -d <device> \
//     --dart-define-from-file=env/local.json --dart-define=PHONE=501000002 --dart-define=JOB=<id>
// PHONE 501000002 (farmer): Əsas → "Traktor çağır" → the one-screen order.
// PHONE 501000003 (owner): Əsas → the jobs nearby → the prefilled offer.
// PHONE 501000004 (driver): Əsas → the invites.
// Then İşlərim, and the job JOB when given (with the driver picker for an owner).
// Prints "SHOT:<name>" and holds still so a watcher can take a screenshot.

import 'dart:async';

import 'package:fermachi/app/router.dart';
import 'package:fermachi/core/auth.dart';
import 'package:fermachi/core/i18n/i18n_runtime.dart';
import 'package:fermachi/core/i18n/locale.dart';
import 'package:fermachi/features/auth/login_screen.dart';
import 'package:fermachi/features/auth/onboarding_screen.dart';
import 'package:fermachi/features/auth/register_screen.dart';
import 'package:fermachi/features/bookings/bookings_screen.dart';
import 'package:fermachi/features/home/home_screen.dart';
import 'package:fermachi/features/tractor/planning_screen.dart';
import 'package:fermachi/features/tractor/tractor_job_screens.dart';
import 'package:fermachi/features/tractor/tractor_order_screen.dart';
import 'package:fermachi/main.dart' as app;
import 'package:fermachi/widgets/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

const _phone = String.fromEnvironment('PHONE', defaultValue: '501000002');
const _job = int.fromEnvironment('JOB');
const _flow = String.fromEnvironment('FLOW');
const _password = String.fromEnvironment('PASSWORD', defaultValue: 'password');

Future<void> pumpUntil(WidgetTester tester, Finder f, {Duration timeout = const Duration(seconds: 30)}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 200));
    if (f.evaluate().isNotEmpty) return;
  }
  throw TestFailure('Timed out waiting for $f');
}

Future<void> shot(WidgetTester tester, String name) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
  // ignore: avoid_print
  print('SHOT:$name');
  for (var i = 0; i < 15; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('tractor jobs: $_phone', (tester) async {
    await app.main();
    final t = translationsFor(AppLocale.az);
    await pumpUntil(tester, find.byWidgetPredicate((w) => w is OnboardingScreen || w is LoginScreen || w is HomeScreen));
    ProviderContainer container() => ProviderScope.containerOf(tester.element(find.byType(MaterialApp).first));

    // Start from the right account.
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
    await tester.enterText(fields.at(0), _phone);
    await tester.enterText(fields.at(1), _password);
    await tester.tap(find.byType(AppButton).first);
    await pumpUntil(tester, find.byType(HomeScreen));

    // Each role's Əsas (KISS): its next step and nothing else.
    await pumpUntil(tester, find.byType(HomeScreen));
    await shot(tester, 'home-$_phone');
    expect(find.text(t.tabs.discover), findsNothing);

    if (_flow == 'fee') {
      // A late cancel (JOB): the fee shows and is paid on its own, by card.
      unawaited(container().read(routerProvider).push('/booking/$_job'));
      await pumpUntil(tester, find.byType(TractorJobScreen));
      await pumpUntil(tester, find.text(t.booking.payCancellationFee));
      await tester.ensureVisible(find.text(t.booking.payCancellationFee));
      await shot(tester, 'fee');
      await tester.tap(find.text(t.booking.payCancellationFee));
      final pay = find.descendant(of: find.byType(BottomSheet), matching: find.byType(AppButton));
      await pumpUntil(tester, pay);
      await tester.tap(pay.last);
      await pumpUntil(tester, find.text(t.booking.payCancellationFee), timeout: const Duration(seconds: 3)).catchError((_) {});
      await shot(tester, 'fee-paid');
      return;
    } else if (_flow == 'planning') {
      unawaited(container().read(routerProvider).push('/tractor/planning'));
      await pumpUntil(tester, find.byType(PlanningScreen));
      await pumpUntil(tester, find.text(t.planning.perHa));
      await shot(tester, 'planning');
    } else if (_phone == '501000002') {
      // Farmer: "Traktor çağır" opens the one-screen order.
      await pumpUntil(tester, find.text(t.kiss.orderCta));
      await tester.tap(find.text(t.kiss.orderCta).first);
      await pumpUntil(tester, find.byType(TractorOrderScreen));
      await pumpUntil(tester, find.text(t.kiss.whatNeeded));
      await tester.pump(const Duration(milliseconds: 600));
      await shot(tester, 'order');
      await tester.tap(find.text('Şumlama').first);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(t.kiss.send), findsWidgets);
      container().read(routerProvider).pop();
      await pumpUntil(tester, find.byType(HomeScreen));
    } else if (_phone == '501000004' || _phone == '501000001' && _flow == 'driver') {
      // Driver: the invites on Əsas.
      await pumpUntil(tester, find.text(t.kiss.invites));
      await shot(tester, 'driver-home');
    } else {
      // Owner: the jobs nearby, one tap from an offer.
      await pumpUntil(tester, find.text(t.tractorJob.nearbyTitle));
      await shot(tester, 'owner-home');
      final offer = find.text(t.tractorJob.sendOffer);
      if (offer.evaluate().isNotEmpty) {
        await tester.ensureVisible(offer.first);
        await tester.tap(offer.first);
        await pumpUntil(tester, find.byType(BottomSheet));
        // Prefilled: the days are there, not "pick the dates".
        expect(find.descendant(of: find.byType(BottomSheet), matching: find.text(t.tractorJob.offerDates)), findsNothing);
        await shot(tester, 'offer-sheet');
        Navigator.of(tester.element(find.byType(BottomSheet))).pop();
        await tester.pump(const Duration(milliseconds: 500));
      }
    }

    // İşlərim: one list, my turn first.
    container().read(routerProvider).go('/bookings');
    await pumpUntil(tester, find.byType(BookingsScreen));
    await shot(tester, 'jobs-$_phone');
    // Profil: the one role and its tools.
    container().read(routerProvider).go('/profile');
    await pumpUntil(tester, find.text(t.kiss.myRole.toUpperCase()).evaluate().isNotEmpty ? find.text(t.kiss.myRole.toUpperCase()) : find.text(t.kiss.change));
    await shot(tester, 'profile-$_phone');

    if (_job > 0) {
      unawaited(container().read(routerProvider).push('/booking/$_job'));
      await pumpUntil(tester, find.byType(TractorJobScreen));
      await shot(tester, 'job');
      // An owner whose job needs an operator: the picker.
      if (find.text(t.tractorJob.findOperator).evaluate().isNotEmpty) {
        await tester.ensureVisible(find.text(t.tractorJob.findOperator));
        await tester.tap(find.text(t.tractorJob.findOperator));
        await pumpUntil(tester, find.text(t.tractorJob.inviteTitle));
        await shot(tester, 'picker');
      }
    }
  });
}
