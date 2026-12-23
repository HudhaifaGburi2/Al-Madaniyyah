// Pictures of the parents' side: the welcome and consent, a child's page, the fruit
// after three letters and the healthy habits. See goldens_test.dart for how they are
// made and updated.
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/design/grove/fruit.dart';
import 'package:madaniyyah/progress/gifts.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/screens/child_screen.dart';
import 'package:madaniyyah/screens/gift_moment_screen.dart';
import 'package:madaniyyah/screens/habits_screen.dart';
import 'package:madaniyyah/screens/parent_screen.dart';
import 'package:madaniyyah/screens/welcome_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/app.dart';
import 'helpers/audio.dart';
import 'helpers/fonts.dart';
import 'helpers/gate.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final skip = !Platform.isLinux;
  late ContentLibrary content;
  setUpAll(() async {
    await loadMdFonts();
    content = await ContentLibrary.load(rootBundle);
  });

  ProgressStore family({required bool arabic}) {
    var now = DateTime(2026, 12, 21, 10);
    final store = ProgressStore.memory(
      clock: () => now,
      settings: const AppSettings(firstRunDone: true, consentDay: '2026-12-20'),
    )..editProfile('p1', nickname: arabic ? 'نور' : 'Noor', girl: true);
    final levels = [for (final s in content.sections) ...content.levelsFor(s.id)];
    for (final (i, l) in levels.take(7).indexed) {
      now = DateTime(2026, 12, 21 + i ~/ 3, 10);
      store.recordLevel(l.id, i.isEven ? 3 : 2);
    }
    store
      ..updateGift('p1', 1, given: true)
      ..toggleHabit(Habit.water)
      ..recordAnswer(levels[4].keyFor(levels[4].items.first), firstTry: false, mixedWith: 'ح')
      ..addProfile(nickname: arabic ? 'سامي' : 'Sami', avatar: 4, girl: false);
    return store;
  }

  for (final (locale, suffix, size) in const [
    (ar, 'ar', Size(392, 873)),
    (en, 'en', Size(392, 873)),
    (ar, 'ar_tablet', Size(820, 1180)),
  ]) {
    Future<void> show(WidgetTester tester, Widget screen, {double? height}) async {
      tester.view.physicalSize = Size(size.width, height ?? size.height);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(mdApp(screen, locale: locale));
      await tester.pumpAndSettle();
    }

    Future<void> picture(String name) => expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/family_${name}_$suffix.png'));

    testWidgets('the welcome, then who will learn ($suffix)', skip: skip, (tester) async {
      final store = ProgressStore.memory()..editProfile('p1', nickname: locale == ar ? 'نور' : 'Noor');
      await show(tester, WelcomeScreen(progress: store, audio: RecordingAudio()));
      await picture('welcome');
      await tester.tap(find.byKey(WelcomeScreen.agreeKey));
      await tester.pumpAndSettle();
      await passGate(tester);
      await picture('children');
    });

    testWidgets('three letters done, then the fruit and the habit ($suffix)', skip: skip, (tester) async {
      final store = family(arabic: locale == ar);
      await show(
        tester,
        GiftMomentScreen(gift: store.active.gifts.last, child: store.active, content: content, audio: RecordingAudio()),
      );
      await picture('gift');
      await tester.tap(find.byKey(GiftMomentScreen.togetherKey));
      await tester.pumpAndSettle();
      await picture('gift_parent');
    });

    testWidgets('the habits, the parents\' area and a child\'s page ($suffix)', skip: skip, (tester) async {
      final store = family(arabic: locale == ar);
      await show(tester, HabitsScreen(progress: store, audio: RecordingAudio()));
      await picture('habits');
      await show(tester, ParentScreen(progress: store, content: content, audio: RecordingAudio()));
      await picture('parents');
      await show(
        tester,
        ChildScreen(childId: 'p1', progress: store, content: content, audio: RecordingAudio()),
        height: 1750,
      );
      await picture('child');
    });
  }

  testWidgets('the eight fruits, alone and in a basket', skip: skip, (tester) async {
    tester.view.physicalSize = const Size(700, 200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      mdHarness(
        Wrap(
          spacing: 24,
          runSpacing: 24,
          children: [
            for (final basket in [false, true])
              for (final f in Fruit.values) FruitPicture(f, size: 60, inBasket: basket),
          ],
        ),
      ),
    );
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/family_fruits.png'));
  });
}
