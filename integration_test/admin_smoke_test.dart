// End-to-end walk through the admin console on a device or simulator, against
// a local API with the demo admin (501000000 / password):
//   flutter test integration_test/admin_smoke_test.dart -d <device> \
//     --dart-define-from-file=env/local.json
// Prints "SHOT:<name>" and holds still at each step, so a watcher can take a
// screenshot (xcrun simctl io booted screenshot).

import 'package:fermachi/app/admin_shell.dart';
import 'package:fermachi/core/i18n/i18n_runtime.dart';
import 'package:fermachi/core/i18n/locale.dart';
import 'package:fermachi/features/admin/inbox_screen.dart';
import 'package:fermachi/features/admin/lookup_screens.dart';
import 'package:fermachi/features/admin/moderation_screens.dart';
import 'package:fermachi/features/admin/support_screens.dart';
import 'package:fermachi/features/auth/login_screen.dart';
import 'package:fermachi/features/auth/onboarding_screen.dart';
import 'package:fermachi/features/auth/register_screen.dart';
import 'package:fermachi/main.dart' as app;
import 'package:fermachi/widgets/ui.dart';
import 'package:flutter/material.dart';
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

/// Let data load, then hold for the screenshot.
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

  testWidgets('admin console: inbox → approve & next → support → lookup', (tester) async {
    await app.main();
    final t = translationsFor(AppLocale.az);
    await pumpUntil(tester, find.byWidgetPredicate((w) => w is OnboardingScreen || w is LoginScreen || w is AdminShell));

    if (find.byType(OnboardingScreen).evaluate().isNotEmpty) {
      await tester.tap(find.text(t.onboarding.skip));
      await pumpUntil(tester, find.byType(RegisterScreen));
      await tester.tap(find.text(t.auth.signIn).last);
      await pumpUntil(tester, find.byType(LoginScreen));
    }
    if (find.byType(LoginScreen).evaluate().isNotEmpty) {
      final fields = find.byType(EditableText);
      await tester.enterText(fields.at(0), '501000000');
      await tester.enterText(fields.at(1), 'password');
      await tester.tap(find.byType(AppButton).first);
    }

    // An admin lands on the console's work inbox.
    await pumpUntil(tester, find.byType(AdminInboxScreen));
    await pumpUntil(tester, find.text(t.admin.inbox.listings));
    await shot(tester, 'inbox');

    // Listings tab → first pending → approve & next.
    await tester.tap(find.text(t.admin.tabs.listings).last);
    await pumpUntil(tester, find.byType(AdminListingsScreen));
    await pumpUntil(tester, find.textContaining('QA Traktor'));
    await shot(tester, 'listings');
    final firstTitle = (tester.widget<Text>(find.textContaining('QA Traktor').first)).data!;
    await tester.tap(find.textContaining('QA Traktor').first);
    await pumpUntil(tester, find.text(t.admin.approveNext));
    await shot(tester, 'review');
    await tester.ensureVisible(find.text(t.admin.approveNext));
    await tester.tap(find.text(t.admin.approveNext));
    // The next listing replaces this one, now first in a shorter queue.
    await pumpUntil(tester, find.descendant(of: find.byType(AppBar), matching: find.textContaining('QA Traktor')));
    final end = DateTime.now().add(const Duration(seconds: 20));
    while (DateTime.now().isBefore(end) &&
        find.descendant(of: find.byType(AppBar), matching: find.text(firstTitle)).evaluate().isNotEmpty) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.descendant(of: find.byType(AppBar), matching: find.text(firstTitle)), findsNothing);
    await shot(tester, 'review-next');
    await tester.tap(find.byType(BackButton).first);
    await pumpUntil(tester, find.byType(AdminListingsScreen));

    // Support: the awaiting thread, a quick reply.
    await tester.tap(find.text(t.admin.tabs.support).last);
    await pumpUntil(tester, find.byType(AdminSupportInboxScreen));
    await pumpUntil(tester, find.textContaining('QA: ödəniş'));
    await shot(tester, 'support');
    await tester.tap(find.textContaining('QA: ödəniş').first);
    await pumpUntil(tester, find.byType(AdminSupportThreadScreen));
    await pumpUntil(tester, find.text(t.admin.quickReplies[1]));
    await tester.tap(find.text(t.admin.quickReplies[1]));
    await tester.pump(const Duration(milliseconds: 300));
    await shot(tester, 'thread');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.tap(find.byType(BackButton).first);
    await pumpUntil(tester, find.text(t.admin.tabs.lookup));

    // Lookup: users, search, one user.
    await tester.tap(find.text(t.admin.tabs.lookup).last);
    await pumpUntil(tester, find.byType(AdminLookupScreen));
    await tester.enterText(find.byType(TextField).first, 'Üzv');
    await pumpUntil(tester, find.text('Üzv 1'));
    await shot(tester, 'lookup');
    await tester.tap(find.text('Üzv 1').first);
    await pumpUntil(tester, find.byType(AdminUserScreen));
    await pumpUntil(tester, find.text(t.admin.user.suspend));
    await shot(tester, 'user');
  });
}
