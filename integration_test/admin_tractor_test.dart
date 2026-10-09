// Admin tractor approvals on a simulator against a local API, as the demo admin
// (501000000 / password), with at least one owner or operator waiting:
//   flutter test integration_test/admin_tractor_test.dart -d <device> \
//     --dart-define-from-file=env/local.json
// Prints "SHOT:<name>" and holds still so a watcher can take a screenshot.

import 'package:fermachi/core/auth.dart';
import 'package:fermachi/core/i18n/i18n_runtime.dart';
import 'package:fermachi/core/i18n/locale.dart';
import 'package:fermachi/features/admin/approvals_screen.dart';
import 'package:fermachi/features/admin/inbox_screen.dart';
import 'package:fermachi/features/admin/lookup_screens.dart';
import 'package:fermachi/features/auth/login_screen.dart';
import 'package:fermachi/features/auth/onboarding_screen.dart';
import 'package:fermachi/features/auth/register_screen.dart';
import 'package:fermachi/features/home/home_screen.dart';
import 'package:fermachi/main.dart' as app;
import 'package:fermachi/widgets/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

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

  testWidgets('admin: approvals in the inbox, the queue, the user', (tester) async {
    await app.main();
    final t = translationsFor(AppLocale.az);
    await pumpUntil(tester, find.byWidgetPredicate((w) => w is OnboardingScreen || w is LoginScreen || w is HomeScreen || w is AdminInboxScreen));
    if (find.byType(HomeScreen).evaluate().isNotEmpty || find.byType(AdminInboxScreen).evaluate().isNotEmpty) {
      await ProviderScope.containerOf(tester.element(find.byType(MaterialApp).first)).read(authProvider.notifier).signOut();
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
    await tester.enterText(fields.at(0), '501000000');
    await tester.enterText(fields.at(1), 'password');
    await tester.tap(find.byType(AppButton).first);

    await pumpUntil(tester, find.byType(AdminInboxScreen));
    await pumpUntil(tester, find.text(t.admin.inbox.approvals));
    await tester.ensureVisible(find.text(t.admin.inbox.approvals));
    await shot(tester, 'inbox');

    await tester.tap(find.text(t.admin.inbox.approvals));
    await pumpUntil(tester, find.byType(AdminApprovalsScreen));
    await pumpUntil(tester, find.byType(TractorAccountCard));
    await shot(tester, 'approvals');

    await tester.tap(find.byType(TractorAccountCard).first.evaluate().isEmpty ? find.byType(Avatar).first : find.descendant(of: find.byType(TractorAccountCard).first, matching: find.byType(Avatar)));
    await pumpUntil(tester, find.byType(AdminUserScreen));
    await pumpUntil(tester, find.text(t.adminTractor.tractorSide));
    await tester.ensureVisible(find.text(t.adminTractor.tractorSide));
    await shot(tester, 'user');
  });
}
