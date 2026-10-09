// Tractor jobs walk-through on a simulator against a local API (switch on):
//   flutter test integration_test/tractor_smoke_test.dart -d <device> \
//     --dart-define-from-file=env/local.json --dart-define=PHONE=501000002 --dart-define=JOB=<id>
// PHONE 501000002 (farmer): the "+" sheet → order wizard, then the job.
// PHONE 501000003 (owner): the "+" sheet → nearby jobs, then the job (and the operator picker).
// PHONE 501000001 (operator): the "+" sheet → invites, then the job.
// Prints "SHOT:<name>" and holds still so a watcher can take a screenshot.

import 'dart:async';

import 'package:fermachi/app/router.dart';
import 'package:fermachi/core/auth.dart';
import 'package:fermachi/core/i18n/i18n_runtime.dart';
import 'package:fermachi/core/i18n/locale.dart';
import 'package:fermachi/features/auth/login_screen.dart';
import 'package:fermachi/features/auth/onboarding_screen.dart';
import 'package:fermachi/features/auth/register_screen.dart';
import 'package:fermachi/features/book/book_screen.dart';
import 'package:fermachi/features/bookings/bookings_screen.dart';
import 'package:fermachi/features/home/home_screen.dart';
import 'package:fermachi/features/tractor/operator_hire.dart';
import 'package:fermachi/features/tractor/planning_screen.dart';
import 'package:fermachi/features/tractor/tractor_job_screens.dart';
import 'package:fermachi/features/tractor/tractor_order_screen.dart';
import 'package:fermachi/main.dart' as app;
import 'package:fermachi/widgets/services_sheet.dart';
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

    // The "+" sheet carries the tractor rows by account type.
    unawaitedSheet(tester);
    await pumpUntil(tester, find.text(t.home.services));
    await shot(tester, 'sheet');

    if (_flow == 'cutover') {
      // The old "post a request" picks a tractor work: it opens the tractor order.
      await tester.tap(find.text(t.home.postRequest));
      await pumpUntil(tester, find.text(t.book.chooseCategory));
      final plowing = find.descendant(of: find.byType(BookScreen), matching: find.text('Şumlama'));
      await pumpUntil(tester, plowing);
      await tester.ensureVisible(plowing.first);
      await tester.tap(plowing.first);
      await pumpUntil(tester, find.byType(TractorOrderScreen));
      await pumpUntil(tester, find.text(t.tractorJob.allWorks));
      await shot(tester, 'cutover');
      container().read(routerProvider).go('/bookings');
      await pumpUntil(tester, find.byType(BookingsScreen));
      await pumpUntil(tester, find.textContaining('TJ-'));
      await shot(tester, 'orders');
    } else if (_flow == 'fee') {
      // A late cancel (JOB): the fee shows and is paid on its own.
      unawaited(container().read(routerProvider).push('/booking/$_job'));
      await pumpUntil(tester, find.byType(TractorJobScreen));
      await pumpUntil(tester, find.text(t.booking.payCancellationFee));
      await tester.ensureVisible(find.text(t.booking.payCancellationFee));
      await shot(tester, 'fee');
      await tester.tap(find.text(t.booking.payCancellationFee));
      await pumpUntil(tester, find.text(t.booking.choosePaymentMethod));
      final pay = find.descendant(of: find.byType(BottomSheet), matching: find.textContaining('${t.booking.pay} '));
      await tester.ensureVisible(pay.last);
      await tester.tap(pay.last);
      await pumpUntil(tester, find.text('OK'));
      await tester.tap(find.text('OK'));
      await pumpUntil(tester, find.text(t.booking.payCancellationFee), timeout: const Duration(seconds: 1)).catchError((_) {});
      await shot(tester, 'fee-paid');
      expect(find.text(t.booking.payCancellationFee), findsNothing);
      return;
    } else if (_flow == 'planning') {
      await tester.tap(find.text(t.planning.title));
      await pumpUntil(tester, find.byType(PlanningScreen));
      await pumpUntil(tester, find.text(t.planning.perHa));
      await shot(tester, 'planning');
      await tester.drag(find.byType(ListView).first, const Offset(0, -700));
      await shot(tester, 'planning-2');
      await tester.drag(find.byType(ListView).first, const Offset(0, -900));
      await shot(tester, 'planning-3');
    } else if (_phone == '501000002') {
      await tester.tap(find.text(t.tractorJob.orderTitle));
      await pumpUntil(tester, find.byType(TractorOrderScreen));
      await pumpUntil(tester, find.text(t.tractorJob.stepWork));
      await shot(tester, 'order-work');
      await tester.tap(find.text('Şum').first);
      await pumpUntil(tester, find.text(t.tractorJob.stepWhere));
      await shot(tester, 'order-where');
    } else if (_phone == '501000001') {
      await tester.tap(find.text(t.tractorJob.invitesTitle));
      await pumpUntil(tester, find.byType(InvitesScreen));
      // A live invite, past ones, or none: let the list load.
      await pumpUntil(tester, find.byWidgetPredicate((w) => w is AppCard || w is EmptyState));
      await shot(tester, 'invites');
    } else {
      await tester.tap(find.text(t.tractorJob.nearbyTitle));
      await pumpUntil(tester, find.byType(NearbyJobsScreen));
      await pumpUntil(tester, find.text(t.tractorJob.allServices));
      await shot(tester, 'nearby');
    }

    if (_job > 0) {
      unawaited(container().read(routerProvider).push('/booking/$_job'));
      await pumpUntil(tester, find.byType(TractorJobScreen));
      await shot(tester, 'job');
      // An owner whose job needs an operator: the picker.
      if (find.text(t.tractorJob.findOperator).evaluate().isNotEmpty) {
        await tester.ensureVisible(find.text(t.tractorJob.findOperator));
        await tester.tap(find.text(t.tractorJob.findOperator));
        await pumpUntil(tester, find.text(t.tractorJob.inviteTitle));
        await tester.tap(find.text('Üzv 1').last);
        await shot(tester, 'picker');
      }
    }
  });
}

/// Opens the services sheet from wherever the tab shell is.
void unawaitedSheet(WidgetTester tester) {
  final ctx = tester.element(find.byType(HomeScreen));
  unawaited(showServicesSheet(ctx));
}
