// The farm of achievement (Hg, 2026-12-23): a palm for each letter, a farm for each bab.
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:madaniyyah/design/grove/farm.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';
import 'package:madaniyyah/main.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/screens/farm_card.dart';
import 'package:madaniyyah/screens/farm_screen.dart';
import 'package:madaniyyah/screens/level_screen.dart';
import 'package:madaniyyah/screens/map_screen.dart';
import 'package:madaniyyah/screens/opening_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/app.dart';
import 'helpers/audio.dart';
import 'helpers/fonts.dart';

void main() {
  late ContentLibrary content;
  final t = lookupL10n(ar);
  setUpAll(() async {
    await loadMdFonts();
    content = await ContentLibrary.load(rootBundle);
  });

  late ProgressStore store;
  late RecordingAudio audio;

  Future<void> launch(WidgetTester tester, {int done = 0}) async {
    OpeningScreen.enabled = false;
    store = ProgressStore.memory(settings: const AppSettings(firstRunDone: true, localeTag: 'ar', allOpen: true));
    for (final l in content.levelsFor('bab1-letters').take(done)) {
      store.recordLevel(l.id, 3);
    }
    audio = RecordingAudio();
    tester.view.physicalSize = const Size(392, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MadaniyyahApp(content: content, progress: store, audio: audio));
    await tester.pumpAndSettle();
  }

  bool planted(WidgetTester tester, String levelId) => tester.widget<FarmSpot>(find.byKey(FarmScreen.spotKey(levelId))).planted;

  testWidgets('each finished letter is a palm in the farm of its bab', (tester) async {
    await launch(tester, done: 2);
    final letters = content.levelsFor('bab1-letters');
    await tester.tap(find.byKey(MapScreen.farmKey));
    await tester.pumpAndSettle();
    expect(planted(tester, letters[0].id), isTrue);
    expect(planted(tester, letters[1].id), isTrue);
    expect(planted(tester, letters[2].id), isFalse);
    expect(find.text(t.farmCount('2', '64')), findsOneWidget);
  });

  testWidgets('the farm of a bab that is not in the app yet waits, with nothing planted', (tester) async {
    await launch(tester, done: 2);
    await tester.tap(find.byKey(MapScreen.farmKey));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(PageView), const Offset(320, 0));
    await tester.pumpAndSettle();
    expect(find.text(t.gateSoonNote), findsOneWidget);
    expect(tester.widgetList<FarmSpot>(find.byType(FarmSpot)).where((s) => s.planted), isEmpty);
  });

  testWidgets('the bab page opens its farm', (tester) async {
    await launch(tester);
    await tester.tap(find.byKey(MapScreen.gateKey(1)));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FarmCard));
    await tester.pumpAndSettle();
    expect(find.byType(FarmScreen), findsOneWidget);
    expect(find.text(t.farmEmpty), findsOneWidget);
  });

  /// Finishes the open level from its last question on.
  Future<void> finish(WidgetTester tester) async {
    for (var i = 0; i < 8 && find.text(t.levelDone).evaluate().isEmpty; i++) {
      final tile = find.byWidgetPredicate((w) => w is ChoiceTile && w.glyph == audio.items.last);
      final next = find.text(t.actionContinue);
      await tester.tap(next.evaluate().isNotEmpty ? next.last : tile.first);
      await tester.pumpAndSettle();
    }
    expect(find.text(t.levelDone), findsOneWidget);
  }

  for (final again in [false, true]) {
    testWidgets(again ? 'a letter practised again plants no second palm' : 'finishing a letter plants its palm', (tester) async {
      await launch(tester, done: again ? 1 : 0);
      final alif = content.levelsFor('bab1-letters').first;
      store.saveResume(alif.id, const LevelResume(seed: 1, index: 2, firstTryRight: 1, missed: [], due: [], known: []));
      Navigator.of(tester.element(find.byType(MapScreen))).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              LevelScreen(section: content.sectionById('bab1-letters')!, level: alif, content: content, progress: store, audio: audio),
        ),
      );
      await tester.pumpAndSettle();
      await finish(tester);
      expect(find.byType(FarmSpot), again ? findsNothing : findsOneWidget);
    });
  }
}
