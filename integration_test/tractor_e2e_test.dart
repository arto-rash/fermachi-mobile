// Full tractor-job walk-through on a simulator, three accounts taking turns
// (FLOWS.md "Traktor işi"): the farmer accepts an offer, the owner hires the
// operator, the operator accepts, the farmer pays, the operator works it, the
// farmer confirms and everyone reviews. Needs a local API with the switch on,
// job JOB already posted with an offer from OWNER, and OPERATOR approved:
//   flutter test integration_test/tractor_e2e_test.dart -d <device> \
//     --dart-define-from-file=env/local.json --dart-define=JOB=51 \
//     --dart-define=FARMER=559900101 --dart-define=OWNER=559900102 \
//     --dart-define=OPERATOR=559900103 --dart-define=PASSWORD=password123 \
//     --dart-define=OWNER_NAME="E2E Sahib" --dart-define=OPERATOR_NAME="E2E Operator" \
//     --dart-define=FARMER_NAME="E2E Fermer"
// Prints "SHOT:<name>" and holds still so a watcher can take a screenshot.

import 'dart:async';

import 'package:fermachi/app/router.dart';
import 'package:fermachi/core/auth.dart';
import 'package:fermachi/core/i18n/i18n_runtime.dart';
import 'package:fermachi/core/i18n/locale.dart';
import 'package:fermachi/features/auth/login_screen.dart';
import 'package:fermachi/features/auth/onboarding_screen.dart';
import 'package:fermachi/features/auth/register_screen.dart';
import 'package:fermachi/features/home/home_screen.dart';
import 'package:fermachi/features/tractor/operator_hire.dart';
import 'package:fermachi/features/tractor/tractor_job_screens.dart';
import 'package:fermachi/main.dart' as app;
import 'package:fermachi/widgets/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

const _job = int.fromEnvironment('JOB');
const _farmer = String.fromEnvironment('FARMER');
const _owner = String.fromEnvironment('OWNER');
const _operator = String.fromEnvironment('OPERATOR');
const _password = String.fromEnvironment('PASSWORD', defaultValue: 'password');
const _ownerName = String.fromEnvironment('OWNER_NAME');
const _operatorName = String.fromEnvironment('OPERATOR_NAME');
const _farmerName = String.fromEnvironment('FARMER_NAME');
/// Resume from this step (1–7) when earlier ones already happened.
const _from = int.fromEnvironment('FROM', defaultValue: 1);
const _to = int.fromEnvironment('TO', defaultValue: 7);

Future<void> pumpUntil(WidgetTester tester, Finder f, {Duration timeout = const Duration(seconds: 40)}) async {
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

  testWidgets('tractor job end to end', (tester) async {
    await app.main();
    final t = translationsFor(AppLocale.az);
    final j = t.tractorJob;
    ProviderContainer container() => ProviderScope.containerOf(tester.element(find.byType(MaterialApp).first));

    Future<void> signInAs(String phone) async {
      await pumpUntil(tester, find.byWidgetPredicate((w) => w is OnboardingScreen || w is LoginScreen || w is HomeScreen || w is TractorJobScreen || w is InvitesScreen));
      if (container().read(authProvider).user != null) {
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
      await tester.enterText(fields.at(0), phone);
      await tester.enterText(fields.at(1), _password);
      await tester.tap(find.byType(AppButton).first);
      await pumpUntil(tester, find.byType(HomeScreen));
    }

    Future<void> openJob() async {
      unawaited(container().read(routerProvider).push('/booking/$_job'));
      await pumpUntil(tester, find.byType(TractorJobScreen));
    }

    /// Tap a button by its label, scrolling it into view first.
    Future<void> tapText(String text, {Finder? within, bool first = false, bool containing = false}) async {
      final f0 = containing ? find.textContaining(text) : find.text(text);
      final all = within == null ? f0 : find.descendant(of: within, matching: f0);
      await pumpUntil(tester, all);
      final f = first ? all.first : all.last;
      await tester.ensureVisible(f);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(f);
      await tester.pump(const Duration(milliseconds: 500));
    }

    if (_from <= 1 && 1 <= _to) {
      // 1. The farmer compares the offers and takes the owner's.
      await signInAs(_farmer);
      await openJob();
      await pumpUntil(tester, find.text(_ownerName));
      await shot(tester, '1-offers');
      // Pick the owner's offer, then agree in the bottom bar.
      await tapText(_ownerName);
      // One tap: the button names the owner, no second question.
      await tapText(j.agreeWith(name: _ownerName));
      await pumpUntil(tester, find.text(j.stage['needs_operator']!));
      await shot(tester, '2-accepted');
    }

    if (_from <= 2 && 2 <= _to) {
      // 2. The owner hires the operator.
      await signInAs(_owner);
      await openJob();
      await tapText(j.findOperator);
      await pumpUntil(tester, find.text(j.inviteTitle));
      await tapText(_operatorName);
      await shot(tester, '3-picker');
      await tapText(j.sendInvite);
      await pumpUntil(tester, find.textContaining(_operatorName));
      await shot(tester, '4-invited');
    }

    if (_from <= 3 && 3 <= _to) {
      // 3. The operator accepts in Dəvətlər.
      await signInAs(_operator);
      unawaited(container().read(routerProvider).push('/tractor/invites'));
      await pumpUntil(tester, find.byType(InvitesScreen));
      await pumpUntil(tester, find.text(j.decline));
      await shot(tester, '5-invite');
      // With several pending invites the list shows the newest (this job) first.
      await tapText(j.accept, first: true);
      await pumpUntil(tester, find.byType(TractorJobScreen));
      await pumpUntil(tester, find.text(j.yourPay));
      await shot(tester, '6-operator-job');
    }

    if (_from <= 4 && 4 <= _to) {
      // 4. The farmer pays into escrow.
      await signInAs(_farmer);
      await openJob();
      // My turn: one "Kartla ödə" button, card only (no method to pick).
      await pumpUntil(tester, find.text(t.kiss.yourTurn));
      final payLabel = find.textContaining(t.kiss.payCard(amount: '').trim());
      await tapText(t.kiss.payCard(amount: '').trim(), first: true, containing: true);
      final payButton = find.descendant(of: find.byType(BottomSheet), matching: payLabel);
      await pumpUntil(tester, payButton);
      expect(find.text(t.booking.choosePaymentMethod), findsNothing);
      await shot(tester, '7-pay');
      await tester.ensureVisible(payButton.last);
      await tester.tap(payButton.last);
      await pumpUntil(tester, find.text(j.stage['ready']!));
      await shot(tester, '8-ready');
    }

    if (_from <= 5 && 5 <= _to) {
      // 5. The operator starts and marks it done with the hectares worked.
      await signInAs(_operator);
      await openJob();
      await tapText(t.booking.startJob);
      await pumpUntil(tester, find.text(t.booking.markDone));
      await tapText(t.booking.markDone);
      await pumpUntil(tester, find.text(t.booking.actualHectares));
      final ha = find.descendant(of: find.byType(BottomSheet), matching: find.byType(EditableText)).first;
      await tester.enterText(ha, '12');
      await shot(tester, '9-done-sheet');
      await tapText(t.booking.markCompleted, within: find.byType(BottomSheet));
      await pumpUntil(tester, find.text(j.stage['awaiting_confirmation']!));
      await shot(tester, '10-awaiting');
    }

    if (_from <= 6 && 6 <= _to) {
      // 6. The farmer sees the bill, confirms, and rates both.
      await signInAs(_farmer);
      await openJob();
      await pumpUntil(tester, find.text(j.settlement));
      await shot(tester, '11-settlement');
      if (find.text(j.stage['completed']!).evaluate().isEmpty) {
        await tapText(t.booking.confirmDone, first: true);
        // The one question kept: it releases the money.
        await pumpUntil(tester, find.text(t.booking.confirmDoneBody));
        await tester.tap(find.text(t.booking.confirmDoneCta).last);
      }
      // Completed: one "Rəy yaz" for everyone (the owner and the driver).
      await pumpUntil(tester, find.text(t.booking.leaveReview));
      await shot(tester, '12-completed');
      await tapText(t.booking.leaveReview);
      await pumpUntil(tester, find.text(t.kiss.reviewTitle));
      expect(find.descendant(of: find.byType(BottomSheet), matching: find.text(_ownerName)), findsOneWidget);
      await tester.enterText(find.descendant(of: find.byType(BottomSheet), matching: find.byType(EditableText)).first, 'Hər şey vaxtında oldu.');
      await tapText(t.kiss.send, within: find.byType(BottomSheet));
      await pumpUntil(tester, find.text(t.booking.leaveReview), timeout: const Duration(seconds: 3)).catchError((_) {});
      expect(find.text(t.booking.leaveReview).hitTestable(), findsNothing);
      await shot(tester, '13-reviewed');
    }

    if (_from <= 7 && 7 <= _to) {
      // 7. The owner and the operator see their share and rate the farmer.
      for (final who in [_owner, _operator]) {
        await signInAs(who);
        await openJob();
        await pumpUntil(tester, find.text(j.settlement));
        await tapText(t.booking.leaveReview);
        await pumpUntil(tester, find.text(t.kiss.reviewTitle));
        expect(find.descendant(of: find.byType(BottomSheet), matching: find.text(_farmerName)), findsOneWidget);
        await tapText(t.kiss.send, within: find.byType(BottomSheet));
        await tester.pump(const Duration(seconds: 2));
        await shot(tester, '14-paid-${who == _owner ? 'owner' : 'operator'}');
      }
    }
  });
}
