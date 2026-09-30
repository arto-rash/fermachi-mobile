// Renders each delight at a few moments and writes PNGs to build/delight_shots/
// for eyeballing a port against the RN original. Not an assertion suite:
// run it when a delight changes.
//   flutter test test/delight_shots_test.dart [--plain-name Bee]

import 'dart:io';
import 'dart:ui' as ui;

import 'package:fermachi/widgets/delights/pool.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _size = Size(390, 844);

Future<void> _shoot(WidgetTester tester, String name, Widget Function() build, List<int> atMs) async {
  tester.view.physicalSize = _size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final key = GlobalKey();
  await tester.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: RepaintBoundary(key: key, child: ColoredBox(color: const Color(0xFFF6F7F2), child: build())),
  ));
  var elapsed = 0;
  final dir = Directory('build/delight_shots')..createSync(recursive: true);
  for (final t in atMs) {
    await tester.pump(Duration(milliseconds: t - elapsed));
    elapsed = t;
    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('${dir.path}/${name}_$t.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }
  // Let every timeline and timer run out before the tree is torn down.
  await tester.pump(const Duration(seconds: 12));
  await tester.pumpWidget(const SizedBox());
}

void main() {
  for (final d in kDelightPool) {
    testWidgets(d.name, (tester) => _shoot(tester, d.name, () => d.build(onDone: () {}), d.shotsAt));
  }
}
