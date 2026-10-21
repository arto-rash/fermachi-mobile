import 'package:fermachi/core/i18n/i18n_runtime.dart';
import 'package:fermachi/core/i18n/locale.dart';
import 'package:fermachi/core/theme/tokens.dart';
import 'package:fermachi/widgets/date_range_sheet.dart';
import 'package:fermachi/widgets/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the range sheet picks two days and greys out days past the cap', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    DateTimeRange? picked;
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(Brightness.light),
      // Above the navigator, as in the app, so the sheet's route sees it.
      builder: (_, child) => L10nScope(strings: translationsFor(AppLocale.az), locale: AppLocale.az, child: child!),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async => picked = await showDateRangeSheet(
              context,
              first: DateTime(2030, 3, 1),
              last: DateTime(2030, 12, 31),
              maxSpanDays: 5,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final choose = find.widgetWithText(AppButton, 'Seç');
    expect(choose, findsOneWidget);

    await tester.tap(find.text('3'));
    await tester.pump();
    // Five days at most: 3..7 March. The 10th can't be the end.
    await tester.tap(find.text('10'), warnIfMissed: false);
    await tester.pump();
    expect(find.textContaining('Son günü seç'), findsOneWidget);

    await tester.tap(find.text('6'));
    await tester.pumpAndSettle();
    await tester.tap(choose);
    await tester.pumpAndSettle();

    expect(picked, isNotNull);
    expect(picked!.start, DateTime(2030, 3, 3));
    expect(picked!.end, DateTime(2030, 3, 6));
  });
}
