// Pictures of the first page, the map, the family session, the parents' area and "Ask the
// tutor" in the languages added on 2026-12-24. See goldens_test.dart for how they are made.
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/screens/ask_tutor_screen.dart';
import 'package:madaniyyah/screens/family_screen.dart';
import 'package:madaniyyah/screens/map_screen.dart';
import 'package:madaniyyah/screens/parent_screen.dart';
import 'package:madaniyyah/screens/welcome_screen.dart';
import 'package:madaniyyah/tutor/tutor_answers.dart';
import 'package:madaniyyah/tutor/tutor_lines.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/app.dart';
import 'helpers/audio.dart';
import 'helpers/fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ContentLibrary content;
  late TutorLines lines;
  late TutorAnswers answers;
  setUpAll(() async {
    await loadMdFonts();
    content = await ContentLibrary.load(rootBundle);
    lines = await TutorLines.load(rootBundle);
    answers = await TutorAnswers.load(rootBundle);
  });

  for (final lang in ['fa', 'uz', 'kk', 'ky']) {
    testWidgets('the main screens ($lang)', skip: !Platform.isLinux, (tester) async {
      tester.view.physicalSize = const Size(392, 873);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final audio = RecordingAudio();
      final store = ProgressStore.memory(settings: const AppSettings(firstRunDone: true, consentDay: '2026-12-20'));
      final letters = content.sections.first.pages.first.items;

      Future<void> picture(String name, Widget screen) async {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(mdApp(screen, locale: Locale(lang)));
        await tester.pumpAndSettle();
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/lang_${name}_$lang.png'));
      }

      await picture('welcome', WelcomeScreen(progress: ProgressStore.memory(), audio: audio));
      await picture('map', MapScreen(content: content, progress: store, audio: audio, tutorLines: lines));
      await picture('parent', ParentScreen(content: content, progress: store, audio: audio));
      await picture('family', FamilyScreen(letter: 'ba', items: [letters[1]], known: letters.sublist(0, 2), lines: lines, audio: audio));
      await tester.tap(find.byKey(FamilyScreen.memberKey(FamilyMember.mother)));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ChunkyButton));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/lang_family_turn_$lang.png'));
      await picture('ask', AskTutorScreen(answers: answers, ask: null));
      await tester.tap(find.text(answers['lesson1']!.question(lang)));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/lang_ask_answer_$lang.png'));
    });
  }
}
