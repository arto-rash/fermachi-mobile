import 'package:fermachi/widgets/delights/ambient.dart';
import 'package:fermachi/widgets/delights/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('taps pass through to the app except on the critter, which reacts', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var buttonTaps = 0, gone = 0;
    await tester.pumpWidget(MaterialApp(
      home: Stack(children: [
        // The app underneath: one big button covering the whole screen.
        Positioned.fill(child: GestureDetector(onTap: () => buttonTaps++, child: const ColoredBox(color: Colors.white))),
        PokeableDelight(kind: PokeKind.zipAway, onGone: () => gone++, child: Bee(onDone: () {})),
      ]),
    ));
    // Mid-flight: the bee is on screen.
    await tester.pump(const Duration(milliseconds: 1100));

    // Empty space far from the bee's path: the app gets the tap.
    await tester.tapAt(const Offset(195, 800));
    expect(buttonTaps, 1);

    // Tap right on the bee's body.
    final body = find.byWidgetPredicate((w) => w is Container && (w.decoration as BoxDecoration?)?.color == const Color(0xFFF4C430));
    expect(body, findsOneWidget);
    final at = tester.getCenter(body);
    expect(at.dx, inInclusiveRange(0, 390), reason: 'the bee must be on screen for this check');
    await tester.tapAt(at);
    expect(buttonTaps, 1, reason: 'a tap on the critter must not reach the app');

    // It zips away and the pass ends early.
    expect(tester.state<PokeableDelightState>(find.byType(PokeableDelight)).poked, isTrue);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(gone, 1);
    await tester.pump(const Duration(seconds: 4));
  });
}
