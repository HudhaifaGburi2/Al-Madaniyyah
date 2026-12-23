// Lesson content for tests: the 28 letters four to a level, each drawn once, so a
// whole level is quick to play. The app's own first lesson is tested in bab1_test.dart.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/content/model.dart';
import 'package:madaniyyah/content/strokes.dart';
import 'package:madaniyyah/screens/bab_screen.dart';
import 'package:madaniyyah/screens/map_screen.dart';

ContentLibrary sampleContent() => ContentLibrary(
  sections: [Section.fromJson(json.decode(File('test/fixtures/sample-letters.json').readAsStringSync()) as Map<String, dynamic>)],
  strokes: LetterStrokes.parseFile(File('assets/content/strokes.json').readAsStringSync()),
);

/// From the hill, through the first gate, to lesson [number]'s letters.
Future<void> openLesson(WidgetTester tester, {int number = 1, bool settle = true}) async {
  await tester.ensureVisible(find.byKey(MapScreen.gateKey(1)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(MapScreen.gateKey(1)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(BabScreen.lessonKey(number)));
  settle ? await tester.pumpAndSettle() : await tester.pump();
}
