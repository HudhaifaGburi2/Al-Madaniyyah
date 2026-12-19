// The map's palm, streak and time limit (tracker P1-05, P1-06, P1-11).
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/design/components/badge_sticker.dart';
import 'package:madaniyyah/design/components/companion_plant.dart';
import 'package:madaniyyah/design/components/parent_gate.dart';
import 'package:madaniyyah/design/components/streak_chip.dart';
import 'package:madaniyyah/main.dart';
import 'package:madaniyyah/progress/days.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/progress/rewards.dart';
import 'package:madaniyyah/screens/level_screen.dart';
import 'package:madaniyyah/screens/map_screen.dart';
import 'package:madaniyyah/screens/sticker_book_screen.dart';
import 'package:madaniyyah/screens/week_sheet.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late ContentLibrary content;
  setUpAll(() async => content = await ContentLibrary.load(rootBundle));
  var now = DateTime(2026, 12, 19, 10); // a Saturday
  late ProgressStore store;
  setUp(() {
    now = DateTime(2026, 12, 19, 10);
    store = ProgressStore.memory(
      clock: () => now,
      settings: const AppSettings(firstRunDone: true, localeTag: 'en'),
    );
  });

  Future<void> launch(WidgetTester tester, {String locale = 'en'}) async {
    store.updateSettings((s) => s.copyWith(localeTag: locale));
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MadaniyyahApp(content: content, progress: store));
    await tester.pumpAndSettle();
  }

  void playOn(String day, int level) {
    now = dayDate(day).add(const Duration(hours: 10));
    store.recordLevel(content.levelsFor('sample-letters')[level].id, 2);
  }

  testWidgets('tapping the streak opens this week, played days marked', (tester) async {
    playOn('2026-12-17', 0);
    playOn('2026-12-18', 1);
    now = DateTime(2026, 12, 19, 10);
    await launch(tester);
    expect(tester.widget<StreakChip>(find.byType(StreakChip)).days, 2);
    await tester.tap(find.byKey(StreakChip.chipKey));
    await tester.pumpAndSettle();
    expect(find.byType(WeekStrip), findsOneWidget);
    expect(find.bySemanticsLabel('Thursday: played'), findsOneWidget);
    expect(find.bySemanticsLabel('Friday: played'), findsOneWidget);
    expect(find.bySemanticsLabel('Saturday: today'), findsOneWidget);
  });

  testWidgets('in Arabic the week starts on Saturday, as the locale says', (tester) async {
    await launch(tester, locale: 'ar');
    await tester.tap(find.byKey(StreakChip.chipKey));
    await tester.pumpAndSettle();
    final strip = tester.widget<WeekStrip>(find.byType(WeekStrip));
    expect(dayDate(strip.streak.week.first.day).weekday, DateTime.saturday);
  });

  testWidgets('tapping the palm opens the sticker book with every sticker, earned ones in colour', (tester) async {
    playOn('2026-12-19', 0);
    await launch(tester);
    await tester.tap(find.byKey(MapScreen.palmKey));
    await tester.pumpAndSettle();
    expect(find.byType(StickerBookScreen), findsOneWidget);
    final stickers = tester.widgetList<BadgeSticker>(find.byType(BadgeSticker, skipOffstage: false)).toList();
    expect(stickers.length, Sticker.values.length);
    expect(stickers.where((s) => s.earned).map((s) => s.title), ['First level']);
  });

  testWidgets('finishing the last level of a world grows the palm on the map', (tester) async {
    final levels = content.levelsFor('sample-letters');
    for (final l in levels.take(levels.length - 1)) {
      store.recordLevel(l.id, 3);
    }
    await launch(tester);
    expect(tester.widget<CompanionPlant>(find.byType(CompanionPlant)).stage, 0);
    store.recordLevel(levels.last.id, 3);
    await tester.pump();
    final palm = tester.widget<CompanionPlant>(find.byType(CompanionPlant));
    expect(palm.stage, greaterThan(0));
    expect(palm.justGrew, isTrue);
  });

  testWidgets('when the daily time is up, a level does not open: a calm rest, and only a grown-up can change it', (tester) async {
    store.updateSettings((s) => s.copyWith(dailyLimitMinutes: 10));
    store.addPlayTime(const Duration(minutes: 10));
    await launch(tester);
    await tester.tap(find.bySemanticsLabel('Level 1'));
    await tester.pumpAndSettle();
    expect(find.byType(LevelScreen), findsNothing);
    expect(find.text('Time to rest'), findsOneWidget);
    expect(find.textContaining(RegExp('[0-9]+ ?(min|sec)')), findsNothing, reason: 'no countdown is shown to the child');
    await tester.tap(find.text('Ask a grown-up'));
    await tester.pumpAndSettle();
    expect(find.byType(ParentGate), findsOneWidget);
  });

  testWidgets('a new day brings the time back', (tester) async {
    store.updateSettings((s) => s.copyWith(dailyLimitMinutes: 10));
    store.addPlayTime(const Duration(minutes: 10));
    now = DateTime(2026, 12, 20, 9);
    await launch(tester);
    await tester.tap(find.bySemanticsLabel('Level 1'));
    await tester.pumpAndSettle();
    expect(find.byType(LevelScreen), findsOneWidget);
  });
}
