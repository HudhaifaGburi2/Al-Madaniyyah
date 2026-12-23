// The remaining design-system parts: companion, stickers, streak, language picker,
// parent gate and parent progress. Checked in Arabic and English where direction matters.
import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/design/components/badge_sticker.dart';
import 'package:madaniyyah/design/components/companion_plant.dart';
import 'package:madaniyyah/design/components/language_picker.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:madaniyyah/design/components/parent_gate.dart';
import 'package:madaniyyah/design/components/parent_progress.dart';
import 'package:madaniyyah/design/components/round_buttons.dart';
import 'package:madaniyyah/design/components/streak_chip.dart';
import 'package:madaniyyah/design/locales.dart';
import 'package:madaniyyah/design/tokens.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:madaniyyah/design/icons.dart';

import 'helpers/app.dart';
import 'helpers/fonts.dart';

/// Where a label's letters are drawn, on screen. Not the label's box: a label in a
/// wide box can draw its letters at either end of it.
Rect textRect(WidgetTester tester, Finder finder) {
  final p = tester.renderObject<RenderParagraph>(finder);
  final boxes = p.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: p.text.toPlainText().length));
  final local = boxes.map((b) => b.toRect()).reduce((a, b) => a.expandToInclude(b));
  return local.shift(p.localToGlobal(Offset.zero));
}

void main() {
  setUpAll(loadMdFonts);
  final tEn = lookupL10n(en);

  group('CompanionPlant', () {
    testWidgets('draws every stage from seed to dates, and a tap is answered', (tester) async {
      var taps = 0;
      for (final stage in [0, 1, 2, 3, 4, 9]) {
        await pumpMd(tester, CompanionPlant(stage: stage, semanticsLabel: 'Your palm tree', onTap: () => taps++));
        expect(tester.takeException(), isNull, reason: 'stage $stage');
      }
      await tester.tap(find.bySemanticsLabel('Your palm tree'));
      expect(taps, 1);
      expect(tester.getSize(find.byType(CompanionPlant)).height, greaterThanOrEqualTo(MdSize.tapKid));
    });

    double scaleOf(WidgetTester tester) => tester
        .widget<Transform>(find.descendant(of: find.byType(CompanionPlant), matching: find.byKey(CompanionPlant.growKey)))
        .transform
        .entry(0, 0); // x scale (the largest-axis scale is always 1: z is not scaled)

    testWidgets('just grown, it grows up out of the pot once, then rests still', (tester) async {
      // Not pumpMd: it settles every animation before returning.
      await tester.pumpWidget(mdHarness(CompanionPlant(stage: 2, justGrew: true, semanticsLabel: 'palm', onTap: () {})));
      await tester.pump(const Duration(milliseconds: 100));
      expect(scaleOf(tester), lessThan(1));
      await tester.pumpAndSettle();
      expect(scaleOf(tester), 1);
      expect(tester.hasRunningAnimations, isFalse, reason: 'no looping animation at rest');
    });

    testWidgets('with reduced motion the new stage simply appears', (tester) async {
      await pumpMd(
        tester,
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: CompanionPlant(stage: 2, justGrew: true, semanticsLabel: 'palm', onTap: () {}),
        ),
      );
      await tester.pump();
      expect(scaleOf(tester), 1);
    });

    test('the palm never shrinks: stages are clamped to what exists', () {
      expect(CompanionPlant.clampStage(-1), 0);
      expect(CompanionPlant.clampStage(7), CompanionPlant.maxStage);
    });
  });

  group('BadgeSticker', () {
    testWidgets('an earned sticker shows its Qaida text; one not yet earned shows a lock', (tester) async {
      await pumpMd(
        tester,
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            BadgeSticker(title: 'First word', family: BadgeFamily.reading, earned: true, glyph: 'كَتَبَ'),
            BadgeSticker(title: 'All letters', family: BadgeFamily.qaida, earned: false, glyph: 'أ‍ي'),
          ],
        ),
      );
      expect(tester.widgetList<QaidaText>(find.byType(QaidaText)).map((q) => q.text), ['كَتَبَ']);
      expect(find.byIcon(MdIcons.lock), findsOneWidget);
      expect(find.bySemanticsLabel('First word'), findsOneWidget);
      expect(find.bySemanticsLabel(tEn.badgeNotYet('All letters')), findsOneWidget);
      expect(tester.getSize(find.byType(BadgeSticker).first), const Size(112, 112));
    });
  });

  group('StreakChip', () {
    testWidgets('shows the days in the locale digits and the shield when it is ready', (tester) async {
      await pumpMd(tester, const StreakChip(days: 12, shieldAvailable: true, practisedToday: true), locale: const Locale('ur'));
      expect(find.text('۱۲'), findsOneWidget);
      expect(find.byIcon(MdIcons.shield), findsOneWidget);
    });

    testWidgets('takes the keyboard focus, and Enter opens it, for a keyboard or a switch', (tester) async {
      var opened = 0;
      await pumpMd(tester, StreakChip(days: 3, shieldAvailable: false, practisedToday: false, onTap: () => opened++));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus?.context;
      expect(focused, isNotNull);
      expect(
        find.descendant(of: find.byType(StreakChip), matching: find.byWidget(focused!.widget)),
        findsOneWidget,
        reason: 'Tab must land on the chip',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(opened, 1);
    });

    testWidgets('is cool grey before today\'s practice and warms to gold after', (tester) async {
      Color fill() => (tester.widget<Container>(find.byKey(StreakChip.chipKey)).decoration! as BoxDecoration).color!;
      await pumpMd(tester, const StreakChip(days: 3, shieldAvailable: false, practisedToday: false));
      expect(fill(), MdColorTokens.light.surfaceSunken);
      expect(find.byIcon(MdIcons.shield), findsNothing);
      await pumpMd(tester, const StreakChip(days: 3, shieldAvailable: false, practisedToday: true));
      expect(fill(), MdColorTokens.light.goldSoft);
      expect(find.bySemanticsLabel(tEn.streakDays(3)), findsOneWidget);
    });
  });

  group('LanguagePicker', () {
    testWidgets('each language is written in its own script and font, and a tap picks it', (tester) async {
      Locale? picked;
      await pumpMd(
        tester,
        SizedBox(
          height: 700,
          child: LanguagePicker(locales: mdLocales, selected: const Locale('ar'), onSelected: (l) => picked = l),
        ),
      );
      expect(find.text(tEn.languageNote), findsOneWidget);
      expect(tester.widget<Text>(find.text('اردو')).style!.fontFamily, MdFonts.cairo);
      expect(find.byIcon(MdIcons.check), findsOneWidget, reason: 'only the current language is ticked');
      await tester.tap(find.text('English').first);
      expect(picked, const Locale('en'));
      expect(tester.getSize(find.ancestor(of: find.text('اردو'), matching: find.byType(InkWell))).height, greaterThanOrEqualTo(56));
    });

    for (final (ui, edge) in [(const Locale('ur'), 'right'), (en, 'left')]) {
      testWidgets('every name starts at the interface start edge, whatever its script ($ui)', (tester) async {
        await pumpMd(
          tester,
          SizedBox(
            height: 700,
            child: LanguagePicker(locales: mdLocales, selected: ui, onSelected: (_) {}),
          ),
          locale: ui,
        );
        // .first is English's own name; the second "English" is its caption.
        final latin = textRect(tester, find.text('English').first), arabic = textRect(tester, find.text('العربية'));
        if (edge == 'right') {
          expect(latin.right, moreOrLessEquals(arabic.right, epsilon: 1));
        } else {
          expect(latin.left, moreOrLessEquals(arabic.left, epsilon: 1));
        }
      });
    }

    testWidgets('lists all 20 launch languages', (tester) async {
      await pumpMd(
        tester,
        SizedBox(
          height: 700,
          child: LanguagePicker(locales: mdLocales, selected: const Locale('en'), onSelected: (_) {}),
        ),
      );
      await tester.scrollUntilVisible(find.text('Русский'), 200);
      expect(find.text('Русский'), findsOneWidget);
    });
  });

  group('ParentGate', () {
    Future<void> hold(WidgetTester tester, Duration d) async {
      final g = await tester.startGesture(tester.getCenter(find.byKey(ParentGate.keyButton)));
      await tester.pump(); // the ring's clock starts on the first frame
      await tester.pump(d);
      await g.up();
      await tester.pump();
    }

    for (final locale in [en, ar]) {
      testWidgets('hold the key for 3 seconds, then answer the sum written in words ($locale)', (tester) async {
        final t = lookupL10n(locale);
        var passed = 0;
        await pumpMd(
          tester,
          ParentGate(onPassed: () => passed++, random: Random(3)),
          locale: locale,
        );
        await hold(tester, const Duration(milliseconds: 2500));
        expect(find.byKey(ParentGate.padKey), findsNothing, reason: 'letting go early keeps the gate shut');
        await hold(tester, ParentGate.holdTime + const Duration(milliseconds: 100));
        final gate = tester.state<ParentGateState>(find.byType(ParentGate));
        final (a, b) = gate.question!;
        final question = t.gateQuestion(t.numberWord('$a'), t.numberWord('$b'));
        expect(find.text(question), findsOneWidget);
        expect(RegExp('[0-9٠-٩۰-۹]').hasMatch(question), isFalse, reason: 'the sum is in words, so a pre-reader cannot match digits');
        for (final d in '${a + b}'.split('')) {
          await tester.tap(find.byKey(ParentGate.digitKey(int.parse(d))));
          await tester.pump();
        }
        await tester.tap(find.text(t.actionOk));
        await tester.pump();
        expect(passed, 1);
      });
    }

    testWidgets('a wrong answer does not open, and goes back to the 3-second hold', (tester) async {
      var passed = 0;
      await pumpMd(tester, ParentGate(onPassed: () => passed++, random: Random(5)));
      await hold(tester, ParentGate.holdTime + const Duration(milliseconds: 100));
      final gate = tester.state<ParentGateState>(find.byType(ParentGate));
      final first = gate.question!;
      final wrong = first.$1 + first.$2 + 1;
      for (final d in '$wrong'.split('')) {
        await tester.tap(find.byKey(ParentGate.digitKey(int.parse(d))));
        await tester.pump();
      }
      await tester.tap(find.text(tEn.actionOk));
      await tester.pump();
      expect(passed, 0);
      expect(gate.answer, isEmpty);
      expect(gate.question, isNull, reason: 'guessing costs a new 3-second hold each time');
      expect(find.byKey(ParentGate.padKey), findsNothing);
      await hold(tester, ParentGate.holdTime + const Duration(milliseconds: 100));
      expect(find.byKey(ParentGate.padKey), findsOneWidget, reason: 'holding again asks a new sum');
    });
  });

  group('ParentProgress', () {
    const items = [
      ProgressRow(glyph: 'ب', name: 'Ba', status: MasteryStatus.mastered),
      ProgressRow(glyph: 'ح', name: 'Ḥa', status: MasteryStatus.practise, mixedWith: 'ه'),
      ProgressRow(glyph: 'خ', name: 'Kha', status: MasteryStatus.fresh),
    ];

    for (final brightness in Brightness.values) {
      testWidgets('shows the summary, a word on every tag and the no-recordings note ($brightness)', (tester) async {
        await pumpMd(
          tester,
          const ParentProgress(summary: 'Yusuf mastered 6 letters.', items: items),
          brightness: brightness,
        );
        expect(find.text('Yusuf mastered 6 letters.'), findsOneWidget);
        for (final word in [tEn.tagMastered, tEn.tagPractise, tEn.tagNew]) {
          expect(find.text(word), findsOneWidget);
        }
        expect(find.textContaining(tEn.mixedWith('ه')), findsOneWidget);
        expect(find.text(tEn.noRecordingsNote), findsOneWidget);
        expect(tester.widgetList<QaidaText>(find.byType(QaidaText)), hasLength(3));
      });
    }

    // One translatable sentence, so each language can order name and letter its own way.
    for (final locale in const [en, ar]) {
      testWidgets('a mixed-up row is one sentence from the translations (${locale.languageCode})', (tester) async {
        await pumpMd(
          tester,
          const ParentProgress(summary: 's', items: items),
          locale: locale,
        );
        expect(find.text(lookupL10n(locale).progressRowMixed('Ḥa', 'ه')), findsOneWidget);
      });
    }
  });

  group('MdRoundButton', () {
    // The play, book and Practise buttons: a keyboard or a switch must reach
    // and press them too.
    testWidgets('takes the keyboard focus, and Enter or Space presses it', (tester) async {
      var pressed = 0;
      await pumpMd(tester, MdRoundButton(icon: MdIcons.ear, label: 'Practise', onTap: () => pressed++));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus?.context;
      expect(focused, isNotNull);
      expect(
        find.descendant(of: find.byType(MdRoundButton), matching: find.byWidget(focused!.widget)),
        findsOneWidget,
        reason: 'Tab must land on the button',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(pressed, 2);
    });
  });
}
