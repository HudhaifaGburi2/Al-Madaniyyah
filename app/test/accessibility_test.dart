// The accessibility pass (tracker P1-14, design system README "Accessibility"):
// contrast, a name on every glyph, live regions for feedback, a visible focus
// ring, and the parent area usable with a keyboard and with switch access.
import 'dart:math';

import 'package:flutter/rendering.dart' show SemanticsAction, SemanticsNode;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/audio/lesson_audio.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:madaniyyah/design/components/parent_gate.dart';
import 'package:madaniyyah/design/components/parent_progress.dart';
import 'package:madaniyyah/design/focus_ring.dart';
import 'package:madaniyyah/design/tokens.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';
import 'package:madaniyyah/lesson/steps.dart';
import 'package:madaniyyah/main.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/progress/rewards.dart';
import 'package:madaniyyah/screens/bab_screen.dart';
import 'package:madaniyyah/screens/map_screen.dart';
import 'package:madaniyyah/screens/parent_screen.dart';
import 'package:madaniyyah/screens/sticker_moment_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/app.dart';
import 'helpers/audio.dart';
import 'helpers/content.dart';

double _contrast(Color a, Color b) {
  final (la, lb) = (a.computeLuminance(), b.computeLuminance());
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  group('colour tokens', () {
    for (final (name, c) in const [('light', MdColorTokens.light), ('dark', MdColorTokens.dark)]) {
      test('$name: text is 4.5:1 on every ground the colour rules allow', () {
        final pairs = {
          for (final g in [c.surface, c.surfaceRaised, c.surfaceSunken, c.brandSoft, c.goldSoft, c.skySoft, c.coralSoft])
            'ink on $g': (c.ink, g),
          'ink-muted on surface': (c.inkMuted, c.surface),
          'ink-muted on surface-raised': (c.inkMuted, c.surfaceRaised),
          'on-brand on brand': (c.onBrand, c.brand),
          'on-sky on sky': (c.onSky, c.sky),
          'on-gold on gold': (c.onGold, c.gold),
          'on-coral on coral': (c.onCoral, c.coral),
          'danger on surface': (c.danger, c.surface),
          'danger on surface-raised': (c.danger, c.surfaceRaised),
        };
        for (final MapEntry(:key, value: (fg, bg)) in pairs.entries) {
          expect(_contrast(fg, bg), greaterThanOrEqualTo(4.5), reason: key);
        }
      });

      test('$name: borders, icons and the focus ring are 3:1', () {
        final pairs = {
          'line-strong on surface': (c.lineStrong, c.surface),
          'line-strong on surface-raised': (c.lineStrong, c.surfaceRaised),
          for (final g in [c.surface, c.surfaceRaised, c.surfaceSunken]) 'focus on $g': (c.focus, g),
          'brand on surface': (c.brand, c.surface),
          'brand on surface-raised': (c.brand, c.surfaceRaised),
          'coral-ink on coral-soft': (c.coralInk, c.coralSoft),
          'gold-ink on surface': (c.goldInk, c.surface),
          'sky on surface-sunken': (c.sky, c.surfaceSunken),
          // A locked node is an inactive control (WCAG 1.4.3 and 1.4.11 exempt it);
          // its number and lock icon are still kept readable.
          'locked-ink on locked': (c.lockedInk, c.locked),
        };
        for (final MapEntry(:key, value: (fg, bg)) in pairs.entries) {
          expect(_contrast(fg, bg), greaterThanOrEqualTo(3), reason: key);
        }
      });
    }
  });

  late ContentLibrary content;
  setUpAll(() => content = sampleContent());

  Future<ProgressStore> launch(WidgetTester tester, Locale locale) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final store = ProgressStore.memory(settings: const AppSettings(firstRunDone: true));
    await tester.pumpWidget(MadaniyyahApp(content: content, audio: RecordingAudio(), progress: store, initialLocale: locale));
    await tester.pumpAndSettle();
    return store;
  }

  /// Every Qaida glyph on screen is announced by its name, never as bare
  /// Arabic text with no name.
  void expectGlyphsNamed(WidgetTester tester, {bool someShown = true}) {
    final glyphs = tester.widgetList<QaidaText>(find.byType(QaidaText)).toList();
    if (someShown) expect(glyphs, isNotEmpty);
    for (final g in glyphs) {
      final labels = _labelsUnder(tester.getSemantics(find.byWidget(g)));
      expect(labels, isNotEmpty, reason: '${g.text} has no name for screen readers');
      // Flutter wraps text of the other direction in invisible bidi marks when it
      // joins labels; strip them so a bare glyph is caught in every language.
      final lines = [for (final l in labels) ...l.split('\n').map((x) => x.replaceAll(_bidiMarks, '').trim())];
      expect(lines, isNot(contains(g.text.trim())), reason: '${g.text} is read out as bare text');
    }
  }

  /// [what] is a live region of its own, holding [words].
  void expectAnnounced(WidgetTester tester, Finder what, String words) {
    final node = tester.getSemantics(what);
    expect(node.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
    expect(_labelsUnder(node).join(' '), contains(words));
  }

  Future<void> checkScreen(WidgetTester tester, {bool glyphs = true}) async {
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    if (glyphs) expectGlyphsNamed(tester);
  }

  for (final locale in const [en, ar]) {
    final lang = locale.languageCode;
    testWidgets('the map and a whole level: contrast, labelled tap targets of 48px or more, named glyphs ($lang)', (tester) async {
      final handle = tester.ensureSemantics();
      await launch(tester, locale);
      final t = lookupL10n(locale);
      await checkScreen(tester, glyphs: false); // the hill
      await tester.tap(find.byKey(MapScreen.gateKey(1)));
      await tester.pumpAndSettle();
      await checkScreen(tester, glyphs: false); // the bab
      await tester.tap(find.byKey(BabScreen.lessonKey(1)));
      await tester.pumpAndSettle();
      await checkScreen(tester, glyphs: false); // the lesson
      await tester.tap(find.bySemanticsLabel(t.levelLabel('1')));
      await tester.pumpAndSettle();
      await checkScreen(tester); // Listen
      await tester.tap(find.widgetWithText(ChunkyButton, t.actionContinue));
      await tester.pumpAndSettle();
      await checkScreen(tester); // Find it
      handle.dispose();
    });

    testWidgets('feedback is announced: right and try again are live regions with their words ($lang)', (tester) async {
      final handle = tester.ensureSemantics();
      final audio = RecordingAudio();
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MadaniyyahApp(
          content: content,
          audio: audio,
          progress: ProgressStore.memory(settings: const AppSettings(firstRunDone: true)),
          initialLocale: locale,
        ),
      );
      await tester.pumpAndSettle();
      final t = lookupL10n(locale);
      await openLesson(tester);
      await tester.tap(find.bySemanticsLabel(t.levelLabel('1')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChunkyButton, t.actionContinue));
      await tester.pumpAndSettle();
      final target = audio.items.last;
      final wrong = tester.widgetList<ChoiceTile>(find.byType(ChoiceTile)).firstWhere((c) => c.glyph != target).glyph;
      Finder tile(String glyph) => find.byWidgetPredicate((w) => w is ChoiceTile && w.glyph == glyph);
      await tester.tap(tile(wrong));
      await tester.pumpAndSettle();
      // The tapped tile itself says so: its name, then "Close! Listen again...".
      expectAnnounced(tester, tile(wrong), t.feedbackTryAgain);
      await tester.tap(tile(target));
      await tester.pumpAndSettle();
      expectAnnounced(tester, find.byType(FeedbackBanner), t.feedbackRight);
      handle.dispose();
    });

    testWidgets('the sticker moment: contrast, labelled tap targets, and its heading is announced ($lang)', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpMd(
        tester,
        const StickerMomentScreen(sticker: Sticker.firstLevel, audio: SilentLessonAudio()),
        locale: locale,
      );
      await checkScreen(tester, glyphs: false);
      final t = lookupL10n(locale);
      expectAnnounced(tester, find.text(t.stickerNew), t.stickerNew);
      handle.dispose();
    });

    testWidgets('the parent area: contrast and labelled tap targets of 48px or more ($lang)', (tester) async {
      final handle = tester.ensureSemantics();
      await launch(tester, locale);
      await tester.tap(find.byKey(MapScreen.parentKey));
      await tester.pumpAndSettle();
      await checkScreen(tester, glyphs: false); // the gate
      await _passGateByKeyboard(tester);
      expect(find.byType(ParentScreen), findsOneWidget);
      await checkScreen(tester, glyphs: false);
      handle.dispose();
    });
  }

  for (final locale in const [en, ar]) {
    testWidgets('the book page, the sticker book and the parent area\'s progress name every glyph (${locale.languageCode})', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final store = await launch(tester, locale);
      final t = lookupL10n(locale);
      // Something missed, so the parent area lists it with what it was mixed with.
      final section = content.sections.first, page = section.pages.first;
      store.recordAnswer(itemKey(section.id, page.id, page.items[1]), firstTry: false, mixedWith: page.items[2].text);
      await tester.pumpAndSettle();

      await openLesson(tester);
      await tester.tap(find.bySemanticsLabel(t.openBook).first);
      await tester.pumpAndSettle();
      expectGlyphsNamed(tester);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline)); // small items grow with zoom (BookPage README)
      for (var i = 0; i < 3; i++) {
        await tester.binding.handlePopRoute(); // Android back: the page, the lesson, the bab
        await tester.pumpAndSettle();
      }

      await tester.tap(find.byKey(MapScreen.palmKey));
      await tester.pumpAndSettle();
      expectGlyphsNamed(tester, someShown: false); // today's stickers carry no letter
      for (var i = 0; i < 3; i++) {
        await tester.binding.handlePopRoute(); // Android back: the page, the lesson, the bab
        await tester.pumpAndSettle();
      }

      await tester.tap(find.byKey(MapScreen.parentKey));
      await tester.pumpAndSettle();
      await _passGateByKeyboard(tester);
      await tester.tap(find.byKey(ParentScreen.childKey(store.active.id)));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.byType(ParentProgress), 200, scrollable: find.byType(Scrollable).last);
      await tester.pumpAndSettle();
      expectGlyphsNamed(tester);
      handle.dispose();
    });
  }

  group('keyboard and switch access in the parent area', () {
    testWidgets('the gate can be passed with a keyboard alone: hold Space for 3 seconds, then type the sum', (tester) async {
      await launch(tester, en);
      await _tabTo(tester, find.byKey(MapScreen.parentKey));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(ParentGate), findsOneWidget);
      await _passGateByKeyboard(tester);
      expect(find.byType(ParentScreen), findsOneWidget);
    });

    testWidgets('a short press of Space is not enough', (tester) async {
      await launch(tester, en);
      await tester.tap(find.byKey(MapScreen.parentKey));
      await tester.pumpAndSettle();
      await _tabTo(tester, _gateHold);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      await tester.pump(const Duration(seconds: 3));
      expect(tester.state<ParentGateState>(find.byType(ParentGate)).question, isNull);
    });

    testWidgets('switch access and screen readers can press and hold the gate button, then answer the sum', (tester) async {
      final handle = tester.ensureSemantics();
      await launch(tester, en);
      await tester.tap(find.byKey(MapScreen.parentKey));
      await tester.pumpAndSettle();
      final t = lookupL10n(en);
      final hold = tester.getSemantics(find.byKey(ParentGate.keyButton));
      expect(hold.getSemanticsData().hasAction(SemanticsAction.longPress), isTrue);
      expect(hold.getSemanticsData().flagsCollection.isButton, isTrue);
      hold.owner!.performAction(hold.id, SemanticsAction.longPress);
      await tester.pumpAndSettle();
      final gate = tester.state<ParentGateState>(find.byType(ParentGate));
      final (a, b) = gate.question!;
      for (final d in '${a + b}'.split('')) {
        final key = tester.getSemantics(find.byKey(ParentGate.digitKey(int.parse(d))));
        key.owner!.performAction(key.id, SemanticsAction.tap);
        await tester.pump();
      }
      final ok = tester.getSemantics(find.widgetWithText(FilledButton, t.actionOk));
      ok.owner!.performAction(ok.id, SemanticsAction.tap);
      await tester.pumpAndSettle();
      expect(find.byType(ParentScreen), findsOneWidget);
      handle.dispose();
    });

    testWidgets('every control in the parent area can be reached with Tab', (tester) async {
      await launch(tester, en);
      await tester.tap(find.byKey(MapScreen.parentKey));
      await tester.pumpAndSettle();
      await _passGateByKeyboard(tester);
      // Every control that can be used now (a disabled one is not in the Tab order).
      final controls = [
        ...tester.elementList(
          find.descendant(
            of: find.byType(ParentScreen),
            matching: find.byWidgetPredicate((w) => w is SwitchListTile && w.onChanged != null),
          ),
        ),
        ...tester.elementList(
          find.descendant(of: find.byType(ParentScreen), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton && w.enabled)),
        ),
      ];
      expect(controls, isNotEmpty);
      final reached = <Element>{};
      for (var i = 0; i < 200 && reached.length < controls.length; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final focused = FocusManager.instance.primaryFocus?.context;
        if (focused == null) continue;
        for (final c in controls) {
          if (c == focused || _isAncestor(c, focused as Element)) reached.add(c);
        }
      }
      final missed = controls.where((c) => !reached.contains(c)).map((c) => c.widget.toStringShort());
      expect(missed, isEmpty);
    });
  });

  group('focus ring', () {
    testWidgets('with a keyboard, the focused control gets a 3px focus-colour ring 4px outside it', (tester) async {
      await launch(tester, en);
      await _tabTo(tester, find.byKey(MapScreen.parentKey));
      final painter = tester.widget<CustomPaint>(find.byKey(MdFocusRingLayer.paintKey)).foregroundPainter! as MdFocusRingPainter;
      final focused = FocusManager.instance.primaryFocus!.context!.findRenderObject()! as RenderBox;
      expect(painter.around, focused.localToGlobal(Offset.zero) & focused.size);
      expect(
        tester.getRect(find.byKey(MapScreen.parentKey)).contains(painter.around!.center),
        isTrue,
        reason: 'the ring is around the grown-ups button',
      );
      expect(painter.gap, 4);
      expect(painter.width, 3);
      expect(painter.color, MdColorTokens.light.focus);
    });

    testWidgets('a finger never shows the ring', (tester) async {
      await launch(tester, en);
      await tester.tap(find.byKey(MapScreen.parentKey));
      await tester.pumpAndSettle();
      final painter = tester.widget<CustomPaint>(find.byKey(MdFocusRingLayer.paintKey)).foregroundPainter! as MdFocusRingPainter;
      expect(painter.around, isNull);
    });

    testWidgets('a ChunkyButton can be focused and pressed with Enter', (tester) async {
      var presses = 0;
      await pumpMd(tester, ChunkyButton(label: 'Continue', onPressed: () => presses++));
      await _tabTo(tester, find.byType(ChunkyButton));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(presses, 1);
    });
  });
}

final _bidiMarks = RegExp('[\u200E\u200F\u202A-\u202E\u2066-\u2069]');

/// The words (labels and values) a screen reader finds at [node] and below it.
List<String> _labelsUnder(SemanticsNode node) {
  final out = <String>[];
  void walk(SemanticsNode n) {
    final data = n.getSemanticsData();
    for (final words in [data.label, data.value]) {
      if (words.isNotEmpty) out.add(words);
    }
    n.visitChildren((c) {
      walk(c);
      return true;
    });
  }

  walk(node);
  return out;
}

bool _isAncestor(Element ancestor, Element child) {
  var found = false;
  child.visitAncestorElements((e) {
    if (e == ancestor) found = true;
    return !found;
  });
  return found;
}

/// Presses Tab until the focus is on or inside [target].

/// The gate's hold button: the Focus that wraps it takes the keyboard.
final _gateHold = find.ancestor(of: find.byKey(ParentGate.keyButton), matching: find.byType(Focus)).first;

Future<void> _tabTo(WidgetTester tester, Finder target) async {
  final element = tester.element(target);
  for (var i = 0; i < 60; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final focused = FocusManager.instance.primaryFocus?.context as Element?;
    if (focused != null && (focused == element || _isAncestor(element, focused))) return;
  }
  fail('Tab never reached ${target.describeMatch(Plurality.one)}');
}

/// Holds Space on the gate button for its hold time, then types the sum with
/// Tab and Enter on the number pad.
Future<void> _passGateByKeyboard(WidgetTester tester) async {
  await _tabTo(tester, _gateHold);
  await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
  await tester.pump(); // the ring starts filling
  await tester.pump(ParentGate.holdTime + const Duration(milliseconds: 100));
  await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
  await tester.pumpAndSettle();
  final gate = tester.state<ParentGateState>(find.byType(ParentGate));
  final (a, b) = gate.question!;
  for (final d in '${a + b}'.split('')) {
    await _tabTo(tester, find.byKey(ParentGate.digitKey(int.parse(d))));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
  }
  final t = L10n.of(tester.element(find.byType(ParentGate)));
  await _tabTo(tester, find.widgetWithText(FilledButton, t.actionOk));
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.pumpAndSettle();
}
