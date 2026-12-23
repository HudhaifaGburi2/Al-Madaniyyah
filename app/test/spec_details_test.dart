// Details from the design system's component specs (tracker P0-20 item 4).
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/content/strokes.dart';
import 'package:madaniyyah/design/components/trace_pad.dart';
import 'package:madaniyyah/design/components/letter_tile.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:madaniyyah/design/locales.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';
import 'package:madaniyyah/main.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/screens/map_screen.dart';
import 'package:madaniyyah/screens/parent_screen.dart';
import 'package:madaniyyah/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/app.dart';
import 'helpers/audio.dart';
import 'helpers/gate.dart';
import 'helpers/content.dart';

void main() {
  late ContentLibrary content;
  setUpAll(() => content = sampleContent());

  group('ChoiceTile', () {
    for (final (name, size, side) in const [('phone', Size(1080, 2400), 136.0), ('tablet', Size(2048, 2732), 160.0)]) {
      testWidgets('is ${side.toInt()}px on a $name', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = size.width > 1500 ? 2 : 2.75;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(mdHarness(ChoiceTile(glyph: 'ب', state: ChoiceState.idle, semanticsLabel: 'Ba', onTap: () {})));
        expect(tester.getSize(find.byType(ChoiceTile)).width, side);
      });
    }
  });

  group('The lesson', () {
    Future<void> openMap(WidgetTester tester, {bool reduced = false}) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      if (reduced) {
        tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      }
      await tester.pumpWidget(
        MadaniyyahApp(
          content: content,
          audio: RecordingAudio(),
          progress: ProgressStore.memory(settings: const AppSettings(firstRunDone: true)),
          initialLocale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();
      await openLesson(tester, settle: false);
    }

    double currentScale(WidgetTester tester) {
      final node = find.byWidgetPredicate((w) => w is LetterTile && w.state == LevelState.current);
      final scale = find.ancestor(of: node, matching: find.byType(ScaleTransition)).first;
      return tester.widget<ScaleTransition>(scale).scale.value;
    }

    testWidgets('the glowing letter pulses once when the lesson opens, then rests', (tester) async {
      await openMap(tester);
      await tester.pump();
      final scales = <double>[];
      for (var i = 0; i < 24; i++) {
        await tester.pump(const Duration(milliseconds: 60));
        scales.add(currentScale(tester));
      }
      expect(scales.reduce((a, b) => a > b ? a : b), greaterThan(1.02));
      await tester.pumpAndSettle();
      expect(currentScale(tester), 1);
    });

    testWidgets('with reduced motion it does not pulse', (tester) async {
      await openMap(tester, reduced: true);
      for (var i = 0; i < 24; i++) {
        await tester.pump(const Duration(milliseconds: 60));
        expect(currentScale(tester), 1);
      }
    });
  });

  group('StarRow', () {
    for (final locale in const [en, ar]) {
      testWidgets('screen readers hear "2 of 3 stars" in the app\'s language (${locale.languageCode})', (tester) async {
        await pumpMd(tester, const StarRow(earned: 2), locale: locale);
        final t = lookupL10n(locale);
        final m = mdLocaleFor(locale);
        expect(find.bySemanticsLabel(t.starsOfThree(mdDigits(2, m), mdDigits(3, m))), findsOneWidget);
      });
    }

    testWidgets('earned stars drop in one by one; with reduced motion they are all there at once', (tester) async {
      await tester.pumpWidget(mdHarness(const StarRow(earned: 3, celebrate: true)));
      double shown(int i) => tester.widget<ScaleTransition>(find.byKey(StarRow.starKey(i))).scale.value;
      await tester.pump(const Duration(milliseconds: 350));
      expect(shown(0), greaterThan(0));
      expect(shown(2), 0, reason: 'the third has not dropped yet');
      await tester.pumpAndSettle();
      expect([shown(0), shown(1), shown(2)], [1, 1, 1]);

      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await tester.pumpWidget(mdHarness(StarRow(key: UniqueKey(), earned: 3, celebrate: true)));
      await tester.pump();
      expect([shown(0), shown(1), shown(2)], [1, 1, 1]);
    });
  });

  group('TracePad', () {
    const ba = LetterStrokes(
      strokes: [
        [Offset(.8, .5), Offset(.2, .5)],
      ],
      dots: [Offset(.5, .75)],
    );

    testWidgets('the start dot pulses a few times when a stroke is waiting, then rests', (tester) async {
      await pumpMd(tester, TracePad(letter: ba, semanticsLabel: 'Trace Ba', onComplete: () {}), settle: false);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(const Duration(seconds: 5));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('with reduced motion the start dot is still', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await pumpMd(tester, TracePad(letter: ba, semanticsLabel: 'Trace Ba', onComplete: () {}), settle: false);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('ChunkyButton', () {
    testWidgets('makes its soft tap when released, not when pressed, and never when it cannot be pressed', (tester) async {
      var taps = 0, presses = 0;
      Widget button({required bool enabled}) => MdButtonSound(
        onRelease: () => taps++,
        child: ChunkyButton(label: 'Continue', onPressed: enabled ? () => presses++ : null),
      );
      await tester.pumpWidget(mdHarness(button(enabled: true)));
      final gesture = await tester.startGesture(tester.getCenter(find.byType(ChunkyButton)));
      await tester.pump();
      expect(taps, 0, reason: 'not on press');
      await gesture.up();
      await tester.pump();
      expect((taps, presses), (1, 1));
      await tester.pumpWidget(mdHarness(button(enabled: false)));
      await tester.tap(find.byType(ChunkyButton));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('the app passes its button sound down to every screen', (tester) async {
      var taps = 0;
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MadaniyyahApp(
          content: content,
          audio: RecordingAudio(),
          progress: ProgressStore.memory(settings: const AppSettings(firstRunDone: true)),
          initialLocale: const Locale('en'),
          onButtonRelease: () => taps++,
        ),
      );
      await tester.pumpAndSettle();
      await openLesson(tester);
      await tester.tap(find.bySemanticsLabel(lookupL10n(en).levelLabel('1')));
      await tester.pumpAndSettle();
      expect(taps, 0, reason: 'a letter is not a ChunkyButton');
      await tester.tap(find.widgetWithText(ChunkyButton, 'Continue'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });
  });

  testWidgets('on a tablet the parent area is a centred column, as wide as the lesson column at most', (tester) async {
    tester.view.physicalSize = const Size(1640, 2360);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MadaniyyahApp(
        content: content,
        progress: ProgressStore.memory(settings: const AppSettings(firstRunDone: true)),
        initialLocale: en,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(MapScreen.parentKey));
    await tester.pumpAndSettle();
    await passGate(tester);
    final list = tester.getRect(find.descendant(of: find.byType(ParentScreen), matching: find.byType(Scrollable)).first);
    expect(list.width, lessThanOrEqualTo(MdSize.contentMaxWidth));
    expect(list.center.dx, closeTo(410, 1));
  });
}
