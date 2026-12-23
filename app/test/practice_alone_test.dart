// The child's own practice (tracker P1-23, C-45): the tutor brings back what
// smart review says is due today, and the child can start it from the map,
// without the parent area. It gives no level stars, keeps to the daily time
// limit, and is gone once the items are practised.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/content/model.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:madaniyyah/design/components/streak_chip.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';
import 'package:madaniyyah/main.dart';
import 'package:madaniyyah/progress/days.dart';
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

  Future<void> launch(WidgetTester tester, {Locale locale = const Locale('en'), Size size = const Size(1080, 2400)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    audio = RecordingAudio();
    store.updateSettings((s) => s.copyWith(localeTag: locale.languageCode));
    await tester.pumpWidget(MadaniyyahApp(content: _content, audio: audio, progress: store, initialLocale: locale));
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

  testWidgets('practice offers yesterday\'s mix-up from its first Find it (P1-22)', (tester) async {
    // تُ is on page 2; yesterday the child picked بَ, from page 1, instead of it.
    now = DateTime(2026, 12, 18, 10);
    store.recordAnswer('syl/p2/i-تُ', firstTry: false, mixedWith: 'بَ');
    now = DateTime(2026, 12, 19, 10);
    await launch(tester);
    await tester.tap(find.byKey(MapScreen.practiseKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.actionContinue).last); // Listen
    await tester.pumpAndSettle();
    expect(audio.items.last, 'تُ');
    final offered = [for (final c in tester.widgetList<ChoiceTile>(find.byType(ChoiceTile))) c.glyph];
    expect(offered, contains('بَ'));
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

  for (final locale in const [Locale('en'), Locale('ar')]) {
    final lang = locale.languageCode;
    testWidgets('the Practise button: contrast, a labelled tap target of 48px or more, Tab and Enter ($lang)', (tester) async {
      final handle = tester.ensureSemantics();
      missedYesterday(['syl/p2/i-تُ']);
      await launch(tester, locale: locale);
      expect(find.byKey(MapScreen.practiseKey), findsOneWidget);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await _tabTo(tester, find.byKey(MapScreen.practiseKey));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(LevelScreen), findsOneWidget, reason: 'Enter starts the practice');
      handle.dispose();
    });

    for (final (name, size) in const [('portrait', Size(1080, 2400)), ('landscape', Size(2400, 1080))]) {
      testWidgets('$name phone, 3x text, a 120-day streak: the top row fits with the Practise button ($lang)', (tester) async {
        missedYesterday(['syl/p2/i-تُ']);
        store.active.days.addAll([for (var i = 1; i <= 120; i++) addDays(store.today, -i)]);
        tester.platformDispatcher.textScaleFactorTestValue = 3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await launch(tester, locale: locale, size: size);
        expect(tester.takeException(), isNull);
        expect(tester.widget<StreakChip>(find.byType(StreakChip)).days, 120);
        final screen = Offset.zero & (tester.view.physicalSize / tester.view.devicePixelRatio);
        final practise = tester.getRect(find.byKey(MapScreen.practiseKey));
        for (final f in [find.byKey(MapScreen.practiseKey), find.byType(StreakChip), find.byKey(MapScreen.parentKey)]) {
          final r = tester.getRect(f);
          expect(screen.contains(r.topLeft) && screen.contains(r.bottomRight), isTrue, reason: '$f at $r');
        }
        expect(practise.overlaps(tester.getRect(find.byType(StreakChip))), isFalse);
        expect(practise.overlaps(tester.getRect(find.byKey(MapScreen.parentKey))), isFalse);
      });
    }
  }
}

/// Presses Tab until the focus is on or inside [target].
Future<void> _tabTo(WidgetTester tester, Finder target) async {
  final element = tester.element(target);
  for (var i = 0; i < 40; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final focused = FocusManager.instance.primaryFocus?.context as Element?;
    if (focused == null) continue;
    var inside = focused == element;
    focused.visitAncestorElements((e) => !(inside = inside || e == element));
    if (inside) return;
  }
  fail('Tab never reached ${target.describeMatch(Plurality.one)}');
}
