// Bab 1 from alif to its end, as a grown-up shows it to someone: every level of all five
// lessons, each family session and review, following only the "Next" buttons.
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:madaniyyah/design/components/trace_pad.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';
import 'package:madaniyyah/main.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/screens/bab_done_screen.dart';
import 'package:madaniyyah/screens/bab_screen.dart';
import 'package:madaniyyah/screens/family_screen.dart';
import 'package:madaniyyah/screens/lesson_screen.dart';
import 'package:madaniyyah/screens/gift_moment_screen.dart';
import 'package:madaniyyah/screens/level_screen.dart';
import 'package:madaniyyah/screens/map_screen.dart';
import 'package:madaniyyah/screens/opening_screen.dart';
import 'package:madaniyyah/tutor/tutor_lines.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/app.dart';
import 'helpers/audio.dart';
import 'helpers/fonts.dart';

/// The app as it is now: no recordings of the tutor's sentences.
class _NoTutorVoice extends RecordingAudio {
  @override
  Future<bool> hasClip(String path) async => false;
}

void main() {
  late ContentLibrary content;
  late TutorLines tutor;
  final t = lookupL10n(ar);
  setUpAll(() async {
    await loadMdFonts();
    content = await ContentLibrary.load(rootBundle);
    tutor = await TutorLines.load(rootBundle);
  });

  late ProgressStore store;
  late RecordingAudio audio;

  Future<void> launch(WidgetTester tester, {bool allOpen = true, RecordingAudio? sound}) async {
    OpeningScreen.enabled = false;
    store = ProgressStore.memory(
      clock: () => DateTime(2026, 12, 23, 9),
      settings: AppSettings(firstRunDone: true, localeTag: 'ar', allOpen: allOpen),
    );
    store.editProfile('p1', nickname: 'يوسف');
    audio = sound ?? RecordingAudio();
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MadaniyyahApp(content: content, progress: store, audio: audio, tutorLines: tutor));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label).last);
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  testWidgets('all five lessons play from alif to the end of the bab', (tester) async {
    await launch(tester);
    await tester.tap(find.byKey(MapScreen.continueKey));
    await tester.pumpAndSettle();
    var families = 0, fruits = 0, taps = 0;
    while (find.byType(BabDoneScreen).evaluate().isEmpty) {
      expect(taps++, lessThan(4000), reason: 'the way on is lost');
      if (find.text(t.actionPutInBook).evaluate().isNotEmpty) {
        await tapText(tester, t.actionPutInBook);
      } else if (find.byType(GiftMomentScreen).evaluate().isNotEmpty) {
        fruits++;
        await tapText(tester, t.giftTogether);
        await tapText(tester, t.giftKeep);
      } else if (find.byType(FamilyScreen).evaluate().isNotEmpty) {
        if (find.text(t.familyYes).evaluate().isNotEmpty) {
          await tapText(tester, t.familyYes);
        } else if (find.text(t.familyStart).evaluate().isNotEmpty) {
          if (families == 0) {
            await tester.ensureVisible(find.byKey(FamilyScreen.memberKey(FamilyMember.mother)));
            await tester.tap(find.byKey(FamilyScreen.memberKey(FamilyMember.mother)));
            await tester.pumpAndSettle();
          }
          await tapText(tester, t.familyStart);
        } else {
          families++;
          await tapText(tester, t.actionContinue);
        }
      } else if (find.text(t.levelDone).evaluate().isNotEmpty) {
        final next = tester.widget<LevelScreen>(find.byType(LevelScreen)).nextLabel;
        await tapText(tester, next ?? t.actionContinue);
      } else if (find.byType(ChoiceTile).evaluate().isNotEmpty && find.byType(FeedbackBanner).evaluate().isEmpty) {
        await tester.tap(find.byWidgetPredicate((w) => w is ChoiceTile && w.glyph == audio.items.last).first);
        await tester.pumpAndSettle();
      } else {
        await tapText(tester, t.actionContinue);
      }
    }
    final levels = [for (final s in content.sections) ...content.levelsFor(s.id)];
    expect(levels, hasLength(64));
    expect([
      for (final l in levels)
        if (!store.isDone(l.id)) l.id,
    ], isEmpty);
    expect(families, store.active.families.length);
    expect(families, 64, reason: 'the fourth step of every letter');
    expect(fruits, 21, reason: 'one after every three letters');

    expect(find.text(t.babDone(content.babs.first.nameAr)), findsOneWidget);
    expect(find.text(t.praiseDrawFor('boy', 'يوسف')), findsOneWidget);
    await tapText(tester, t.actionContinue);
    expect(find.byType(MapScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, timeout: const Timeout(Duration(minutes: 5)));

  testWidgets('every lesson, family session and drawing is one tap away when all is open', (tester) async {
    await launch(tester, sound: _NoTutorVoice());
    await tester.tap(find.byKey(MapScreen.gateKey(1)));
    await tester.pumpAndSettle();
    expect(audio.log, contains('clips:bab1.m4a'));
    for (var n = 1; n <= 5; n++) {
      await tester.ensureVisible(find.byKey(BabScreen.lessonKey(n)));
      await tester.tap(find.byKey(BabScreen.lessonKey(n)));
      await tester.pumpAndSettle();
      expect(audio.log.last, 'clips:bab1-lesson$n.m4a', reason: 'the reciter says the title');
      expect(find.text(t.reviewRow), findsWidgets);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(LessonScreen), findsNothing);
    }
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(MapScreen.familyKey));
    await tester.pumpAndSettle();
    expect(find.text(t.familyStart), findsOneWidget);
    expect(find.text(t.familyAgain), findsNothing, reason: 'nothing to hear again until the tutor is recorded');
  });

  testWidgets('for a child, drawings are not skipped and sessions wait for the row', (tester) async {
    await launch(tester, allOpen: false);
    store.saveResume(
      content.levelsFor('bab1-letters').first.id,
      const LevelResume(seed: 1, index: 2, firstTryRight: 1, missed: [], due: [], known: []),
    );
    await tester.tap(find.byKey(MapScreen.continueKey));
    await tester.pumpAndSettle();
    expect(find.byType(TracePad), findsOneWidget);
    expect(find.text(t.actionContinue), findsNothing);
  });
}
