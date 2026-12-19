// The child's own practice (tracker P1-23, C-45): the tutor brings back what
// smart review says is due today, and the child can start it from the map,
// without the parent area. It gives no level stars, keeps to the daily time
// limit, and is gone once the items are practised.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/content/model.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';
import 'package:madaniyyah/main.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/screens/level_screen.dart';
import 'package:madaniyyah/screens/map_screen.dart';

import 'helpers/audio.dart';

const _src = ContentSource(kind: 'sample');

final _content = ContentLibrary(
  sections: [
    Section(
      id: 'syl',
      order: 1,
      titleAr: 'syl',
      sample: true,
      source: _src,
      pages: [
        BookPage(
          id: 'p1',
          number: 1,
          items: [
            for (final t in ['بَ', 'بِ', 'بُ', 'تَ']) Item(id: 'i-$t', text: t, kind: ItemKind.syllable),
          ],
        ),
        BookPage(
          id: 'p2',
          number: 2,
          items: [
            for (final t in ['تِ', 'تُ', 'ثَ', 'ثِ']) Item(id: 'i-$t', text: t, kind: ItemKind.syllable),
          ],
        ),
      ],
    ),
  ],
  strokes: const {},
);

void main() {
  var now = DateTime(2026, 12, 19, 10);
  late ProgressStore store;
  late RecordingAudio audio;
  final t = lookupL10n(const Locale('en'));

  setUp(() {
    now = DateTime(2026, 12, 19, 10);
    store = ProgressStore.memory(
      clock: () => now,
      settings: const AppSettings(firstRunDone: true, localeTag: 'en'),
    );
  });

  Future<void> launch(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    audio = RecordingAudio();
    await tester.pumpWidget(MadaniyyahApp(content: _content, audio: audio, progress: store, initialLocale: const Locale('en')));
    await tester.pumpAndSettle();
  }

  void missedYesterday(List<String> keys) {
    now = DateTime(2026, 12, 18, 10);
    for (final k in keys) {
      store.recordAnswer(k, firstTry: false);
    }
    now = DateTime(2026, 12, 19, 10);
  }

  /// Plays the level on screen to its end screen, each Find it right the first time.
  Future<List<String>> playThrough(WidgetTester tester) async {
    final asked = <String>[];
    for (var guard = 0; guard < 40 && find.text(t.levelDone).evaluate().isEmpty; guard++) {
      if (find.byType(ChoiceTile).evaluate().isNotEmpty) {
        final target = audio.items.last;
        asked.add(target);
        await tester.tap(find.descendant(of: find.byType(ChoiceTile), matching: find.text(target)));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text(t.actionContinue).last);
      await tester.pumpAndSettle();
    }
    expect(find.text(t.levelDone), findsOneWidget);
    return asked;
  }

  testWidgets('with nothing due today, the map offers no practice', (tester) async {
    store.recordAnswer('syl/p1/i-بَ', firstTry: true); // right today: due again tomorrow
    await launch(tester);
    expect(find.byType(MapScreen), findsOneWidget);
    expect(find.byKey(MapScreen.practiseKey), findsNothing);
  });

  testWidgets('what was missed yesterday is due today: the child starts its practice from the map', (tester) async {
    missedYesterday(['syl/p2/i-تُ', 'syl/p2/i-ثِ']);
    await launch(tester);
    expect(find.bySemanticsLabel(t.practiseAlone), findsOneWidget);

    await tester.tap(find.byKey(MapScreen.practiseKey));
    await tester.pumpAndSettle();
    expect(tester.widget<LevelScreen>(find.byType(LevelScreen)).practice, isTrue);
    expect((await playThrough(tester)).toSet(), {'تُ', 'ثِ'});
    await tester.tap(find.text(t.actionContinue).last);
    await tester.pumpAndSettle();

    expect(find.byType(LevelScreen), findsNothing);
    expect(find.byType(MapScreen), findsOneWidget);
    expect(store.active.levels, isEmpty, reason: 'practice gives no level stars');
    expect(store.active.items['syl/p2/i-تُ']!.right, greaterThanOrEqualTo(1), reason: 'the answers are saved');
    expect(find.byKey(MapScreen.practiseKey), findsNothing, reason: 'practised: nothing is due until tomorrow');
  });

  testWidgets('when the daily time is up, practice waits too', (tester) async {
    missedYesterday(['syl/p2/i-تُ']);
    store.updateSettings((s) => s.copyWith(dailyLimitMinutes: 10));
    store.addPlayTime(const Duration(minutes: 10));
    await launch(tester);
    await tester.tap(find.byKey(MapScreen.practiseKey));
    await tester.pumpAndSettle();
    expect(find.byType(LevelScreen), findsNothing);
    expect(find.text(t.restTitle), findsOneWidget);
  });
}
