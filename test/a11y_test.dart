import 'dart:math' as math;

import 'package:fermachi/core/i18n/i18n_runtime.dart';
import 'package:fermachi/core/i18n/locale.dart';
import 'package:fermachi/core/theme/tokens.dart';
import 'package:fermachi/widgets/chips.dart';
import 'package:fermachi/widgets/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {Brightness brightness = Brightness.light}) => MaterialApp(
  theme: buildTheme(brightness),
  home: L10nScope(
    strings: translationsFor(AppLocale.az),
    locale: AppLocale.az,
    child: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  ),
);

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('shared controls are labelled, readable and big enough to tap (${brightness.name})', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppButton('Sifariş ver', onPressed: () {}),
              const SizedBox(height: 8),
              AppButton('Ləğv et', variant: ButtonVariant.outline, onPressed: () {}),
              const SizedBox(height: 8),
              TextLink('Şifrəni unutmusunuz?', onPressed: () {}),
              const SizedBox(height: 8),
              Row(
                children: [
                  Pill('Hamısı', active: true, onPressed: () {}),
                  const SizedBox(width: 8),
                  Pill('Texnika', active: false, onPressed: () {}),
                ],
              ),
              const SizedBox(height: 8),
              const AppField(label: 'Tam ad', placeholder: 'Adınız', error: 'Adınızı yazın.'),
            ],
          ),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });
  }

  test('dark tokens keep text readable', () {
    double contrast(Color a, Color b) {
      final la = a.computeLuminance(), lb = b.computeLuminance();
      return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
    }

    for (final k in [AppTokens.light, AppTokens.dark]) {
      expect(contrast(k.foreground, k.background), greaterThanOrEqualTo(4.5));
      expect(contrast(k.foreground, k.card), greaterThanOrEqualTo(4.5));
      expect(contrast(k.muted, k.card), greaterThanOrEqualTo(4.5));
      expect(contrast(k.primary, k.card), greaterThanOrEqualTo(4.5));
      expect(contrast(k.primaryForeground, k.primary), greaterThanOrEqualTo(4.5));
      expect(contrast(k.primary, k.primarySoft), greaterThanOrEqualTo(4.5));
    }
  });

  testWidgets('chips report their selected state', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        Row(
          children: [
            Pill('Hamısı', active: true, onPressed: () {}),
            Pill('Texnika', active: false, onPressed: () {}),
          ],
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Hamısı')),
      matchesSemantics(
        isSelected: true,
        hasSelectedState: true,
        isButton: true,
        hasTapAction: true,
        isEnabled: true,
        hasEnabledState: true,
        label: 'Hamısı',
        isFocusable: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });
}
