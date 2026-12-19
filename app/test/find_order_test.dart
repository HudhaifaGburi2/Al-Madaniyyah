// Find it shows its tiles in the same order, left to right, in every language
// (tracker C-15, P0-20 item 7): the child matches shapes, not reading order, and
// a teacher helping in another language sees the same screen.
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/screens/level_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/app.dart';
import 'helpers/audio.dart';

void main() {
  late ContentLibrary content;
  setUpAll(() async => content = await ContentLibrary.load(rootBundle));

  Future<List<String>> tilesLeftToRight(WidgetTester tester, Locale locale) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final section = content.sections.first;
    await tester.pumpWidget(
      mdApp(
        LevelScreen(
          key: UniqueKey(),
          level: content.levelsFor(section.id).first,
          section: section,
          content: content,
          progress: ProgressStore.memory(),
          audio: RecordingAudio(),
          random: Random(5),
        ),
        locale: locale,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ChunkyButton)); // Listen, Continue
    await tester.pumpAndSettle();
    final tiles = tester.widgetList<ChoiceTile>(find.byType(ChoiceTile)).toList()
      ..sort((a, b) => tester.getCenter(find.byWidget(a)).dx.compareTo(tester.getCenter(find.byWidget(b)).dx));
    return [for (final t in tiles) t.glyph];
  }

  testWidgets('the same tiles in the same order in Arabic and English', (tester) async {
    final english = await tilesLeftToRight(tester, en);
    final arabic = await tilesLeftToRight(tester, ar);
    expect(english, hasLength(3));
    expect(arabic, english);
  });
}
