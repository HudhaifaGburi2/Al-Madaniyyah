// The parent area behind the gate (tracker P1-10, P1-11, P1-12): the gate stays
// open 5 minutes; up to 4 children with a nickname and a picture; progress with
// the top 3 missed sounds; time limit, language, sound and speaking switches;
// the microphone only after a grown-up agrees. No donations (D-16).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/design/components/parent_gate.dart';
import 'package:madaniyyah/design/components/parent_progress.dart';
import 'package:madaniyyah/design/components/profile_avatar.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';
import 'package:madaniyyah/main.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/design/components/round_buttons.dart';
import 'package:madaniyyah/screens/child_screen.dart';
import 'package:madaniyyah/screens/level_screen.dart';
import 'package:madaniyyah/screens/map_screen.dart';
import 'package:madaniyyah/screens/parent_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/gate.dart';
import 'helpers/content.dart';

void main() {
  late ContentLibrary content;
  setUpAll(() => content = sampleContent());
  var now = DateTime(2026, 12, 19, 10);
  late ProgressStore store;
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
    await tester.pumpWidget(MadaniyyahApp(content: content, progress: store));
    await tester.pumpAndSettle();
  }

  Future<void> openParentArea(WidgetTester tester) async {
    await tester.tap(find.byKey(MapScreen.parentKey));
    await tester.pumpAndSettle();
    if (find.byType(ParentGate).evaluate().isNotEmpty) await passGate(tester);
  }

  /// From the parent area to the page of the child playing.
  Future<void> openChild(WidgetTester tester) async {
    await tester.tap(find.byKey(ParentScreen.childKey(store.active.id)));
    await tester.pumpAndSettle();
  }

  Future<void> scrollTo(WidgetTester tester, Finder f) async {
    await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
  }

  testWidgets('the grown-ups button opens the gate, and only passing it opens the parent area', (tester) async {
    await launch(tester);
    await tester.tap(find.byKey(MapScreen.parentKey));
    await tester.pumpAndSettle();
    expect(find.byType(ParentGate), findsOneWidget);
    expect(find.byType(ParentScreen), findsNothing);
    await passGate(tester);
    expect(find.byType(ParentScreen), findsOneWidget);
  });

  // Q-14 as recommended (C-44), and the ParentGate README: the gate closes when the
  // child's screen returns, so a child cannot walk back in within the 5 minutes.
  testWidgets('closing the parent area shuts the gate: the next visit asks again at once', (tester) async {
    await launch(tester);
    await openParentArea(tester);
    await tester.tap(find.byKey(ParentScreen.closeKey));
    await tester.pumpAndSettle();
    expect(store.parentGateOpen, isFalse);

    now = now.add(const Duration(minutes: 1));
    await tester.tap(find.byKey(MapScreen.parentKey));
    await tester.pumpAndSettle();
    expect(find.byType(ParentGate), findsOneWidget, reason: 'one minute later, the gate asks again');
    expect(find.byType(ParentScreen), findsNothing);
  });

  testWidgets('leaving the parent area with the back gesture shuts the gate too', (tester) async {
    await launch(tester);
    await openParentArea(tester);
    expect(find.byType(ParentScreen), findsOneWidget);
    await tester.binding.handlePopRoute(); // Android back, or the iOS edge swipe
    await tester.pumpAndSettle();
    expect(find.byType(MapScreen), findsOneWidget);

    now = now.add(const Duration(minutes: 1));
    await tester.tap(find.byKey(MapScreen.parentKey));
    await tester.pumpAndSettle();
    expect(find.byType(ParentGate), findsOneWidget);
  });

  testWidgets('a grown-up adds children with a nickname and a picture, up to 4', (tester) async {
    await launch(tester);
    await openParentArea(tester);
    for (final name in ['Noor', 'Sami', 'Ali', 'Omar']) {
      await tester.tap(find.byKey(ParentScreen.addChildKey));
      await tester.pumpAndSettle();
      expect(find.text('Use a nickname, not a real name'), findsOneWidget);
      await tester.enterText(find.byType(TextField), name);
      await tester.tap(find.byKey(ProfileAvatar.choiceKey(2)));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
    }
    // The first one added is the child the app started with, who had no name yet.
    expect(store.profiles.map((p) => p.nickname), ['Noor', 'Sami', 'Ali', 'Omar']);
    expect(store.profiles.last.avatar, 2);
    expect(find.byKey(ParentScreen.addChildKey), findsNothing, reason: 'a family has at most 4 children');
  });

  testWidgets('choosing who plays switches the map to that child\'s stars', (tester) async {
    final level = content.levelsFor('sample-letters').first;
    store.recordLevel(level.id, 3);
    store.addProfile(nickname: 'Noor', avatar: 1);
    await launch(tester);
    await openParentArea(tester);
    await tester.tap(find.text('Noor'));
    await tester.pumpAndSettle();
    expect(store.active.nickname, isEmpty, reason: 'looking at a child does not change who plays');
    await tester.tap(find.byKey(ChildScreen.playKey));
    await tester.pumpAndSettle();
    expect(store.active.nickname, 'Noor');
    expect(store.isDone(level.id), isFalse);
  });

  testWidgets('deleting a child asks first, then removes their progress', (tester) async {
    store.addProfile(nickname: 'Gone', avatar: 1);
    await launch(tester);
    await openParentArea(tester);
    await tester.tap(find.byKey(ParentScreen.editKey(store.profiles.last.id)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Gone and all their progress?'), findsOneWidget);
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(store.profiles.map((p) => p.nickname), ['']);
  });

  testWidgets('progress shows the top 3 sounds the child keeps missing', (tester) async {
    final items = content.sections.first.pages.first.items;
    String key(int i) => 'sample-letters/${content.sections.first.pages.first.id}/${items[i].id}';
    for (var n = 0; n < 4; n++) {
      for (var i = 0; i <= n && i < 4; i++) {
        store.recordAnswer(key(i), firstTry: false, mixedWith: items[5].text);
      }
    }
    await launch(tester);
    await openParentArea(tester);
    await openChild(tester);
    await scrollTo(tester, find.byType(ParentProgress));
    final progress = tester.widget<ParentProgress>(find.byType(ParentProgress));
    expect(progress.items.map((r) => r.glyph), [items[0].text, items[1].text, items[2].text]);
    expect(progress.items.first.mixedWith, items[5].text);
    expect(progress.items.every((r) => r.status == MasteryStatus.practise), isTrue);
  });

  testWidgets('the top missed sounds skip ones the book no longer has', (tester) async {
    // The family played the sample; then the real import arrived with other ids (C-21).
    final items = content.sections.first.pages.first.items;
    final real = 'sample-letters/${content.sections.first.pages.first.id}/${items[0].id}';
    for (final gone in ['old-section/p1/a', 'old-section/p1/b', 'old-section/p1/c']) {
      for (var n = 0; n < 5; n++) {
        store.recordAnswer(gone, firstTry: false);
      }
    }
    store.recordAnswer(real, firstTry: false);
    await launch(tester);
    await openParentArea(tester);
    await openChild(tester);
    await scrollTo(tester, find.byType(ParentProgress));
    final progress = tester.widget<ParentProgress>(find.byType(ParentProgress));
    expect(progress.items.map((r) => r.glyph), [items[0].text]);
  });

  testWidgets('when Practise together ends the child is on the map, and the gate asks again', (tester) async {
    final items = content.sections.first.pages.first.items;
    store.recordAnswer('sample-letters/${content.sections.first.pages.first.id}/${items[0].id}', firstTry: false);
    await launch(tester);
    await openParentArea(tester);
    await openChild(tester);
    await scrollTo(tester, find.text('Practise together'));
    await tester.tap(find.text('Practise together'));
    await tester.pumpAndSettle();
    expect(find.byType(LevelScreen), findsOneWidget);
    // The grown-up hands the phone over; the child stops the level.
    await tester.tap(find.byType(MdCloseButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stop'));
    await tester.pumpAndSettle();
    expect(find.byType(ParentScreen), findsNothing, reason: 'never back inside the parent area without the gate');
    expect(find.byType(MapScreen), findsOneWidget);
    await tester.tap(find.byKey(MapScreen.parentKey));
    await tester.pumpAndSettle();
    expect(find.byType(ParentGate), findsOneWidget);
  });

  testWidgets('sound effects, the time limit and the language are set here, at once', (tester) async {
    await launch(tester);
    await openParentArea(tester);
    await scrollTo(tester, find.byKey(ParentScreen.effectsKey));
    await tester.tap(find.byKey(ParentScreen.effectsKey));
    await tester.pumpAndSettle();
    expect(store.settings.effectsOn, isFalse);

    await scrollTo(tester, find.text('15 min'));
    await tester.tap(find.text('15 min'));
    await tester.pumpAndSettle();
    expect(store.settings.dailyLimitMinutes, 15);

    await scrollTo(tester, find.text('العربية'));
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(store.settings.localeTag, 'ar');
    expect(find.text('اللغة'), findsOneWidget, reason: 'the switch applies at once');
    expect(Directionality.of(tester.element(find.byType(ParentScreen))), TextDirection.rtl);
  });

  testWidgets('the language can go back to following the phone', (tester) async {
    tester.platformDispatcher.localesTestValue = [const Locale('ar', 'EG')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await launch(tester);
    expect(Directionality.of(tester.element(find.byType(MapScreen))), TextDirection.ltr, reason: 'English was picked');
    await openParentArea(tester);
    await scrollTo(tester, find.byKey(ParentScreen.followPhoneKey));
    expect(tester.widget<SwitchListTile>(find.byKey(ParentScreen.followPhoneKey)).value, isFalse);
    await tester.tap(find.byKey(ParentScreen.followPhoneKey));
    await tester.pumpAndSettle();
    expect(store.settings.localeTag, isNull);
    expect(Directionality.of(tester.element(find.byType(ParentScreen))), TextDirection.rtl, reason: 'the phone is in Arabic');
    expect(tester.widget<SwitchListTile>(find.byKey(ParentScreen.followPhoneKey)).value, isTrue);

    final english = find.text('English').first; // its own name and its English name are the same word
    await scrollTo(tester, english);
    await tester.tap(english);
    await tester.pumpAndSettle();
    expect(store.settings.localeTag, 'en', reason: 'picking a language stops following the phone');
    expect(tester.widget<SwitchListTile>(find.byKey(ParentScreen.followPhoneKey)).value, isFalse);
  });

  // D-16: no donations. The app is fully free and never keeps a child's recordings.
  for (final lang in ['en', 'ar']) {
    testWidgets('the parent area has no donate switch: no recordings are ever kept ($lang)', (tester) async {
      store.updateSettings((s) => s.copyWith(localeTag: lang));
      await launch(tester);
      await openParentArea(tester);
      await scrollTo(tester, find.byKey(ParentScreen.followPhoneKey)); // the settings card is just above
      expect(find.byKey(ParentScreen.speakingKey), findsOneWidget);
      expect(find.textContaining(lang == 'en' ? 'Donat' : 'تبرع'), findsNothing);
    });
  }

  test('no string in the app offers donating', () {
    expect(File('lib/l10n/app_en.arb').readAsStringSync().toLowerCase(), isNot(contains('donat')));
    expect(File('lib/l10n/app_ar.arb').readAsStringSync(), isNot(contains('تبرع')));
  });

  testWidgets('the microphone consent says nothing is kept, and offers no donating', (tester) async {
    expect(lookupL10n(const Locale('en')).micConsentBody, isNot(contains('donate')));
    expect(lookupL10n(const Locale('ar')).micConsentBody, isNot(contains('تبرع')));
  });

  testWidgets('speaking checks need a grown-up to agree to the microphone first', (tester) async {
    await launch(tester);
    await openParentArea(tester);
    await scrollTo(tester, find.byKey(ParentScreen.speakingKey));

    await tester.tap(find.byKey(ParentScreen.speakingKey));
    await tester.pumpAndSettle();
    expect(find.text("May we use your child's voice?"), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(store.settings.micConsent, isFalse);
    expect(store.settings.speakingOn, isFalse);

    await tester.tap(find.byKey(ParentScreen.speakingKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('I agree'));
    await tester.pumpAndSettle();
    expect(store.settings.micConsent, isTrue);
    expect(store.settings.speakingOn, isTrue);

    await scrollTo(tester, find.text('Withdraw consent'));
    await tester.tap(find.text('Withdraw consent'));
    await tester.pumpAndSettle();
    expect(store.settings.micConsent, isFalse);
    expect(store.settings.speakingOn, isFalse);
  });

  test('the microphone can be used only with consent and speaking on', () {
    expect(canUseMicrophone(const AppSettings()), isFalse);
    expect(canUseMicrophone(const AppSettings(speakingOn: true)), isFalse);
    expect(canUseMicrophone(const AppSettings(micConsent: true)), isFalse);
    expect(canUseMicrophone(const AppSettings(micConsent: true, speakingOn: true)), isTrue);
  });
}
