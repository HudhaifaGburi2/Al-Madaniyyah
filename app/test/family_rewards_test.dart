// The parents' side Hg asked for on 2026-12-23: consent before anything opens, children
// added by the parents, a fruit suggested after every three letters, healthy habits,
// and what each child has finished.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/design/components/parent_gate.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';
import 'package:madaniyyah/main.dart';
import 'package:madaniyyah/progress/gifts.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/screens/child_screen.dart';
import 'package:madaniyyah/screens/gift_card.dart';
import 'package:madaniyyah/screens/gift_moment_screen.dart';
import 'package:madaniyyah/screens/habits_screen.dart';
import 'package:madaniyyah/screens/map_screen.dart';
import 'package:madaniyyah/screens/parent_screen.dart';
import 'package:madaniyyah/screens/welcome_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/app.dart';
import 'helpers/audio.dart';
import 'helpers/content.dart';
import 'helpers/gate.dart';

class _Kept implements ProgressStorage {
  String? data;
  @override
  Future<void> keepDamaged() async => fail('nothing here is damaged');
  @override
  Future<String?> read() async => data;
  @override
  Future<void> write(String d) async => data = d;
}

void main() {
  late ContentLibrary content;
  setUpAll(() => content = sampleContent());
  var now = DateTime(2026, 12, 23, 10);
  late ProgressStore store;
  setUp(() {
    now = DateTime(2026, 12, 23, 10);
    store = ProgressStore.memory(
      clock: () => now,
      settings: const AppSettings(firstRunDone: true, localeTag: 'en'),
    );
  });

  void finish(ProgressStore store, int from, int to) {
    for (final l in content.levelsFor('sample-letters').sublist(from, to)) {
      store.recordLevel(l.id, 3);
    }
  }

  Future<void> launch(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MadaniyyahApp(content: content, progress: store));
    await tester.pumpAndSettle();
  }

  Future<void> openParentArea(WidgetTester tester) async {
    await tester.tap(find.byKey(MapScreen.parentKey));
    await tester.pumpAndSettle();
    await passGate(tester);
  }

  testWidgets('on the hill: a dot tells the parents a fruit waits, and the child opens the habits', (tester) async {
    await launch(tester);
    bool dot() => tester.widget<Badge>(find.descendant(of: find.byKey(MapScreen.parentKey), matching: find.byType(Badge))).isLabelVisible;
    expect(dot(), isFalse);
    finish(store, 0, 3);
    await tester.pumpAndSettle();
    expect(dot(), isTrue);
    await tester.tap(find.byKey(MapScreen.habitsKey));
    await tester.pumpAndSettle();
    expect(find.byType(HabitsScreen), findsOneWidget);
  });

  group('consent', () {
    setUp(() => WelcomeScreen.enabled = true);
    tearDown(() => WelcomeScreen.enabled = false);

    testWidgets('nothing opens before a grown-up agrees behind the gate, then adds the children', (tester) async {
      await launch(tester);
      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.byType(MapScreen), findsNothing);

      await tester.tap(find.byKey(WelcomeScreen.agreeKey));
      await tester.pumpAndSettle();
      expect(find.byType(ParentGate), findsOneWidget);
      expect(store.settings.consentDay, isNull, reason: 'the gate is not passed yet');
      await passGate(tester);

      for (final name in ['Noor', 'Sami']) {
        await tester.tap(find.byKey(WelcomeScreen.addKey));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), name);
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
      }
      expect(store.profiles.map((p) => p.nickname), ['Noor', 'Sami'], reason: 'no unnamed child is left behind');

      await tester.tap(find.byKey(WelcomeScreen.continueKey));
      await tester.pumpAndSettle();
      expect(store.settings.consentDay, '2026-12-23');
      expect(find.byType(MapScreen), findsOneWidget);
    });

    testWidgets('a parent can take the consent back, and the app waits for a new one with progress kept', (tester) async {
      store.updateSettings((s) => s.copyWith(consentDay: '2026-12-20', micConsent: true, speakingOn: true));
      finish(store, 0, 1);
      await launch(tester);
      await openParentArea(tester);
      await tester.scrollUntilVisible(find.byKey(ParentScreen.withdrawKey), 300, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ParentScreen.withdrawKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Withdraw consent').last);
      await tester.pumpAndSettle();
      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(store.settings.consentDay, isNull);
      expect(canUseMicrophone(store.settings), isFalse);
      expect(store.active.levels, hasLength(1));
    });
  });

  group('fruits', () {
    test('every third new letter earns one; a replay earns nothing', () {
      finish(store, 0, 2);
      expect(store.active.gifts, isEmpty);
      finish(store, 0, 2);
      expect(store.active.gifts, isEmpty);
      finish(store, 2, 3);
      expect(store.active.gifts.single.steps, [for (final l in content.levelsFor('sample-letters').take(3)) l.id]);
      finish(store, 0, 3);
      expect(store.active.gifts, hasLength(1));
      finish(store, 3, 6);
      expect(store.active.gifts.map((g) => g.fruit), [Fruit.dates, Fruit.banana]);
      expect(store.active.gifts.map((g) => g.habit), [Habit.water, Habit.teeth]);
    });

    test('none when the parents switched the suggestions off', () {
      store.updateSettings((s) => s.copyWith(giftsOn: false));
      finish(store, 0, 3);
      expect(store.active.gifts, isEmpty);
    });

    test('fruits, habits and the consent are still there after closing the app', () async {
      final kept = _Kept();
      final first = await ProgressStore.open(kept, clock: () => now);
      first.updateSettings((s) => s.copyWith(consentDay: '2026-12-23', giftsOn: true));
      finish(first, 0, 3);
      first
        ..updateGift('p1', 1, fruit: Fruit.figs)
        ..updateGift('p1', 1, given: true)
        ..toggleHabit(Habit.water);
      await first.saved;
      final again = await ProgressStore.open(kept, clock: () => now);
      expect(again.settings.consentDay, '2026-12-23');
      expect(json.encode(again.active.gifts.single.toJson()), json.encode(first.active.gifts.single.toJson()));
      expect(again.active.gifts.single.fruit, Fruit.figs);
      expect(again.active.gifts.single.given, '2026-12-23');
      expect(again.active.habits, {
        Habit.water: {'2026-12-23'},
      });
    });

    testWidgets('it waits for the parents, who can pick another and say it was given', (tester) async {
      store.editProfile('p1', nickname: 'Noor', girl: true);
      finish(store, 0, 3);
      await launch(tester);
      await openParentArea(tester);
      expect(find.text('A fruit for Noor'), findsOneWidget);
      expect(find.text('She finished three new steps. We suggest: dates.'), findsOneWidget);
      await tester.tap(find.byKey(GiftCard.anotherKey('p1', 1)));
      await tester.pumpAndSettle();
      expect(find.textContaining('bananas'), findsOneWidget);
      await tester.tap(find.byKey(GiftCard.givenKey('p1', 1)));
      await tester.pumpAndSettle();
      expect(find.byType(GiftCard), findsNothing);
      expect(store.active.gifts.single.given, '2026-12-23');
    });
  });

  for (final locale in [en, ar]) {
    testWidgets('the child calls a parent, and together they see the fruit and hear the habit ($locale)', (tester) async {
      finish(store, 0, 3);
      final audio = RecordingAudio();
      tester.view.physicalSize = const Size(320, 568); // the smallest phone
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        mdApp(
          GiftMomentScreen(gift: store.active.gifts.single, child: store.active, content: content, audio: audio),
          locale: locale,
        ),
      );
      await tester.pumpAndSettle();
      final t = lookupL10n(locale);
      expect(find.text(t.giftKidCall), findsOneWidget);
      expect(audio.prompts, ['giftKidCall']);
      await tester.ensureVisible(find.byKey(GiftMomentScreen.togetherKey));
      await tester.tap(find.byKey(GiftMomentScreen.togetherKey));
      await tester.pumpAndSettle();
      expect(find.text(t.giftParentBody(t.fruitName('dates'))), findsOneWidget);
      expect(find.text(t.habitWater), findsOneWidget);
      expect(audio.prompts, ['giftKidCall', 'habitWater']);
    });
  }

  testWidgets('a habit is said aloud and marked for today; a second tap takes it back', (tester) async {
    finish(store, 0, 3);
    final audio = RecordingAudio();
    await tester.pumpWidget(mdApp(HabitsScreen(progress: store, audio: audio)));
    await tester.pumpAndSettle();
    expect(find.byKey(HabitsScreen.habitKey(Habit.teeth)), findsNothing, reason: 'it comes with the next fruit');
    await tester.tap(find.byKey(HabitsScreen.habitKey(Habit.water)));
    await tester.pumpAndSettle();
    expect(store.active.habits[Habit.water], {'2026-12-23'});
    expect(audio.prompts, ['habitsAsk', 'habitWater']);
    await tester.tap(find.byKey(HabitsScreen.habitKey(Habit.water)));
    await tester.pumpAndSettle();
    expect(store.active.habits[Habit.water], isEmpty);
    expect(audio.prompts, hasLength(2));
  });

  testWidgets('a child\'s page counts only that child\'s own steps', (tester) async {
    finish(store, 0, 3);
    store.addProfile(nickname: 'Sami', avatar: 1);
    await tester.pumpWidget(
      mdApp(ChildScreen(childId: 'p1', progress: store, content: content, audio: RecordingAudio())),
    );
    await tester.pumpAndSettle();
    final total = content.levelsFor('sample-letters').length;
    expect(find.text('3 of $total steps'), findsOneWidget);
    expect(find.text('9'), findsOneWidget, reason: 'three stars each');
    await tester.pumpWidget(
      mdApp(ChildScreen(key: UniqueKey(), childId: 'p2', progress: store, content: content, audio: RecordingAudio())),
    );
    await tester.pumpAndSettle();
    expect(find.text('0 of $total steps'), findsOneWidget);
  });

  testWidgets('deleting a child from their page goes back to the parents\' area', (tester) async {
    store.addProfile(nickname: 'Sami', avatar: 1);
    await launch(tester);
    await openParentArea(tester);
    await tester.tap(find.text('Sami'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit Sami'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(find.byType(ChildScreen), findsNothing);
    expect(find.byType(ParentScreen), findsOneWidget);
    expect(store.profiles, hasLength(1));
  });
}
