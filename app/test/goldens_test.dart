// Pictures of the key screens in Arabic and English, so the look can be checked
// against the design system's previews (tracker P1-15). Rendered on Linux only:
// other systems draw text a few pixels differently.
// Shadows are drawn without blur here (flutter_test sets debugDisableShadows), so
// raised cards show a hard band under them; on a phone it is the soft shadow-card.
// Update with: flutter test --update-goldens test/goldens_test.dart
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/design/components/badge_sticker.dart';
import 'package:madaniyyah/design/components/companion_plant.dart';
import 'package:madaniyyah/design/components/language_picker.dart';
import 'package:madaniyyah/design/components/letter_card.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:madaniyyah/design/components/parent_gate.dart';
import 'package:madaniyyah/design/components/parent_progress.dart';
import 'package:madaniyyah/design/components/streak_chip.dart';
import 'package:madaniyyah/design/components/trace_pad.dart';
import 'package:madaniyyah/design/locales.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';
import 'package:madaniyyah/main.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/screens/level_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/app.dart';
import 'helpers/audio.dart';
import 'helpers/fonts.dart';

late ContentLibrary content;
final skip = !Platform.isLinux;

Future<void> phone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(392, 873);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> pumpLevel(WidgetTester tester, Locale locale) async {
  await phone(tester);
  final section = content.sections.single;
  await tester.pumpWidget(mdApp(
    LevelScreen(
      level: content.levelsFor(section.id).first,
      section: section,
      content: content,
      progress: ProgressStore.memory(settings: pastFirstRun),
      audio: RecordingAudio(),
      random: Random(7),
    ),
    locale: locale,
  ));
  await tester.pumpAndSettle();
}


/// A family that has already picked its language (first run is tested in first_run_test.dart).
const pastFirstRun = AppSettings(firstRunDone: true);

void main() {
  setUpAll(() async {
    await loadMdFonts();
    content = await ContentLibrary.load(rootBundle);
  });

  for (final locale in const [en, ar]) {
    final t = lookupL10n(locale);

    testWidgets('map ($locale)', skip: skip, (tester) async {
      await phone(tester);
      final progress = ProgressStore.memory(settings: pastFirstRun)
        ..recordLevel(content.levelsFor('sample-letters')[0].id, 3)
        ..recordLevel(content.levelsFor('sample-letters')[1].id, 2);
      await tester.pumpWidget(MadaniyyahApp(content: content, progress: progress, audio: RecordingAudio(), initialLocale: locale));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/map_${locale.languageCode}.png'));
    });

    testWidgets('listen ($locale)', skip: skip, (tester) async {
      await pumpLevel(tester, locale);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/listen_${locale.languageCode}.png'));
    });

    testWidgets('find it, after one miss ($locale)', skip: skip, (tester) async {
      await pumpLevel(tester, locale);
      await tester.tap(find.text(t.actionContinue));
      await tester.pumpAndSettle();
      await tester.tap(find.byWidgetPredicate((w) => w is ChoiceTile && w.glyph != 'ا').first);
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/find_miss_${locale.languageCode}.png'));
      await tester.tap(find.byWidgetPredicate((w) => w is ChoiceTile && w.glyph == 'ا'));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/find_right_${locale.languageCode}.png'));
    });

    testWidgets('trace it, then the stars ($locale)', skip: skip, (tester) async {
      await pumpLevel(tester, locale);
      String? heard;
      for (var guard = 0; guard < 12 && find.byType(TracePad).evaluate().isEmpty; guard++) {
        if (find.byType(LetterCard).evaluate().isNotEmpty) {
          heard = tester.widget<LetterCard>(find.byType(LetterCard)).glyph;
        } else {
          await tester.tap(find.byWidgetPredicate((w) => w is ChoiceTile && w.glyph == heard));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.text(t.actionContinue));
        await tester.pumpAndSettle();
      }
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/trace_${locale.languageCode}.png'));
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets('the parts sheet: companion, stickers, streak, gate, parent progress ($brightness)', skip: skip, (tester) async {
      await phone(tester);
      tester.view.physicalSize = const Size(392, 1400);
      await tester.pumpWidget(mdApp(
        const Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsetsDirectional.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  CompanionPlant(stage: 0, semanticsLabel: 'seed', onTap: _none),
                  CompanionPlant(stage: 2, semanticsLabel: 'young', onTap: _none),
                  CompanionPlant(stage: 4, semanticsLabel: 'dates', onTap: _none),
                ]),
                SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  BadgeSticker(title: 'Qaida', family: BadgeFamily.qaida, earned: true, glyph: 'ب'),
                  BadgeSticker(title: 'Word', family: BadgeFamily.reading, earned: true, glyph: 'كَتَبَ'),
                  BadgeSticker(title: 'Habit', family: BadgeFamily.habit, earned: false),
                ]),
                SizedBox(height: 12),
                Wrap(spacing: 8, children: [
                  StreakChip(days: 4, shieldAvailable: false, practisedToday: false),
                  StreakChip(days: 12, shieldAvailable: true, practisedToday: true),
                ]),
                SizedBox(height: 12),
                ParentGate(onPassed: _none),
                SizedBox(height: 12),
                ParentProgress(summary: 'Yusuf mastered 6 letters this week. Next: practise ح.', items: [
                  ProgressRow(glyph: 'ب', name: 'Ba', status: MasteryStatus.mastered),
                  ProgressRow(glyph: 'ح', name: 'Ḥa', status: MasteryStatus.practise, mixedWith: 'ه'),
                  ProgressRow(glyph: 'خ', name: 'Kha', status: MasteryStatus.fresh),
                ]),
              ],
            ),
          ),
        ),
        brightness: brightness,
      ));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/parts_${brightness.name}.png'));
    });
  }

  testWidgets('the language picker (ur)', skip: skip, (tester) async {
    await phone(tester);
    await tester.pumpWidget(mdApp(
      Scaffold(
        body: Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: LanguagePicker(locales: mdLocales, selected: const Locale('ur'), onSelected: (_) {}),
        ),
      ),
      locale: const Locale('ur'),
    ));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/language_picker_ur.png'));
  });
}

void _none() {}
