// The design system's lesson and map components, each checked in Arabic and English.
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/strokes.dart';
import 'package:madaniyyah/design/components/lesson_progress.dart';
import 'package:madaniyyah/design/components/letter_card.dart';
import 'package:madaniyyah/design/components/letter_tile.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:madaniyyah/design/components/trace_pad.dart';
import 'package:madaniyyah/design/tokens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:madaniyyah/design/icons.dart';

import 'helpers/app.dart';
import 'helpers/fonts.dart';

void main() {
  setUpAll(loadMdFonts);

  group('LetterCard', () {
    for (final locale in [ar, en]) {
      testWidgets('shows the glyph in the Qaida font and replays on tap ($locale)', (tester) async {
        var plays = 0;
        await pumpMd(
          tester,
          LetterCard(glyph: 'بَ', semanticsLabel: 'Ba', playLabel: 'Listen again', onPlay: () => plays++),
          locale: locale,
        );
        final glyph = tester.widget<QaidaText>(find.byType(QaidaText));
        expect(glyph.text, 'بَ');
        expect(glyph.size, QaidaSize.xl);
        await tester.tap(find.bySemanticsLabel('Listen again'));
        expect(plays, 1);
        expect(tester.getSize(find.bySemanticsLabel('Listen again')).height, greaterThanOrEqualTo(MdSize.tapKid));
      });
    }

    testWidgets('shows the joined forms when given', (tester) async {
      await pumpMd(tester, LetterCard(glyph: 'ج', forms: const ['جـ', 'ـجـ', 'ـج'], playLabel: 'Play', onPlay: () {}));
      expect(find.byType(QaidaText), findsNWidgets(4));
    });
  });

  group('LessonProgress', () {
    Future<(Rect, Rect)> bars(WidgetTester tester, Locale locale) async {
      await pumpMd(
        tester,
        SizedBox(
          width: 380,
          child: LessonProgress(done: 3, total: 6, closeLabel: 'Close', onClose: () {}),
        ),
        locale: locale,
      );
      return (tester.getRect(find.byKey(LessonProgress.trackKey)), tester.getRect(find.byKey(LessonProgress.fillKey)));
    }

    testWidgets('fills from the start edge in English (left)', (tester) async {
      final (track, fill) = await bars(tester, en);
      expect(fill.width, closeTo(track.width / 2, 1));
      expect(fill.left, closeTo(track.left, 1));
    });

    testWidgets('fills from the start edge in Arabic (right)', (tester) async {
      final (track, fill) = await bars(tester, ar);
      expect(fill.width, closeTo(track.width / 2, 1));
      expect(fill.right, closeTo(track.right, 1));
    });

    testWidgets('the close button sits at the start edge and is a kid-sized target', (tester) async {
      var closed = 0;
      await pumpMd(
        tester,
        SizedBox(
          width: 380,
          child: LessonProgress(done: 0, total: 6, closeLabel: 'Close', onClose: () => closed++),
        ),
        locale: ar,
      );
      final close = find.bySemanticsLabel('Close');
      expect(tester.getCenter(close).dx, greaterThan(tester.getCenter(find.byKey(LessonProgress.trackKey)).dx));
      expect(tester.getSize(close).height, greaterThanOrEqualTo(MdSize.tapKid));
      await tester.tap(close);
      expect(closed, 1);
    });
  });

  group('LetterTile', () {
    testWidgets('a done letter shows its stars', (tester) async {
      await pumpMd(
        tester,
        SizedBox(width: 90, child: LetterTile(glyphs: const ['ب'], state: LevelState.done, stars: 2, semanticsLabel: 'Ba', onTap: () {})),
      );
      expect(find.text('ب'), findsOneWidget);
      expect(find.byIcon(MdIcons.star), findsNWidgets(2));
      expect(find.byIcon(MdIcons.starOutline), findsOneWidget);
    });

    testWidgets('the next letter shows play, a waiting one shows a lock, and both take taps', (tester) async {
      final taps = <String>[];
      await pumpMd(
        tester,
        SizedBox(
          width: 90,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LetterTile(glyphs: const ['ا'], state: LevelState.current, semanticsLabel: 'Alif', onTap: () => taps.add('current')),
              const SizedBox(height: 20),
              LetterTile(glyphs: const ['ب'], state: LevelState.locked, semanticsLabel: 'Ba', onTap: () => taps.add('locked')),
            ],
          ),
        ),
      );
      expect(find.byIcon(MdIcons.play), findsOneWidget);
      expect(find.byIcon(MdIcons.lock), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Alif'));
      await tester.tap(find.bySemanticsLabel('Ba'));
      expect(taps, ['current', 'locked']);
      expect(tester.getSize(find.byType(LetterTile).first).shortestSide, greaterThanOrEqualTo(MdSize.tapKid));
    });
  });

  group('TracePad', () {
    const alif = LetterStrokes(
      strokes: [
        [Offset(.5, .15), Offset(.5, .85)],
      ],
      dots: [],
    );
    const ba = LetterStrokes(
      strokes: [
        [Offset(.82, .38), Offset(.5, .63), Offset(.18, .4)],
      ],
      dots: [Offset(.5, .8)],
    );

    Future<void> drag(WidgetTester tester, List<Offset> unitPoints) async {
      final pad = tester.getRect(find.byType(TracePad));
      Offset at(Offset u) => pad.topLeft + Offset(u.dx * pad.width, u.dy * pad.height);
      final g = await tester.startGesture(at(unitPoints.first));
      for (var i = 1; i < unitPoints.length; i++) {
        final a = unitPoints[i - 1], b = unitPoints[i];
        for (var t = 1; t <= 10; t++) {
          await g.moveTo(at(Offset.lerp(a, b, t / 10)!));
        }
      }
      await g.up();
      await tester.pump();
    }

    for (final locale in [ar, en]) {
      testWidgets('tracing alif along its guide completes it ($locale)', (tester) async {
        var done = 0;
        await pumpMd(
          tester,
          TracePad(letter: alif, semanticsLabel: 'Trace Alif', onComplete: () => done++),
          locale: locale,
        );
        await drag(tester, alif.strokes.single);
        expect(done, 1);
      });
    }

    testWidgets('a trace far from the guide does not complete it', (tester) async {
      var done = 0;
      await pumpMd(tester, TracePad(letter: alif, semanticsLabel: 'Trace Alif', onComplete: () => done++));
      await drag(tester, const [Offset(.1, .5), Offset(.3, .5)]);
      expect(done, 0);
    });

    testWidgets('ba completes after its stroke and then its dot', (tester) async {
      var done = 0;
      await pumpMd(tester, TracePad(letter: ba, semanticsLabel: 'Trace Ba', onComplete: () => done++));
      await drag(tester, ba.strokes.single);
      expect(done, 0);
      final pad = tester.getRect(find.byType(TracePad));
      await tester.tapAt(pad.topLeft + Offset(.5 * pad.width, .8 * pad.height));
      await tester.pump();
      expect(done, 1);
    });

    /// The radius ba's dot is painted with now (it sits at 0.5, 0.8 of the 280 pad).
    double dotRadius(WidgetTester tester) {
      final radii = <double>[];
      expect(
        find.descendant(of: find.byType(TracePad), matching: find.byType(CustomPaint)).first,
        paints..everything((method, args) {
          if (method == #drawCircle && ((args[0] as Offset) - const Offset(140, 224)).distance < 1) radii.add(args[1] as double);
          return true;
        }),
      );
      return radii.single;
    }

    testWidgets('once the strokes are traced, the dot to tap pulses a few times, then rests', (tester) async {
      await pumpMd(tester, TracePad(letter: ba, semanticsLabel: 'Trace Ba', onComplete: () {}));
      expect(dotRadius(tester), 10);
      await drag(tester, ba.strokes.single);
      final sizes = <double>[];
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 60));
        sizes.add(dotRadius(tester));
      }
      expect(sizes.any((r) => r > 11), isTrue, reason: 'sizes: $sizes');
      await tester.pumpAndSettle();
      expect(dotRadius(tester), 10, reason: 'then it rests');
    });

    testWidgets('under reduced motion the dot to tap does not pulse', (tester) async {
      await pumpMd(
        tester,
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: TracePad(letter: ba, semanticsLabel: 'Trace Ba', onComplete: () {}),
          ),
        ),
      );
      await drag(tester, ba.strokes.single);
      await tester.pump(const Duration(milliseconds: 120));
      expect(dotRadius(tester), 10);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('inside a page that scrolls, a downward stroke inks the pad instead of scrolling', (tester) async {
      var done = 0;
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await pumpMd(
        tester,
        SizedBox(
          height: 300,
          child: SingleChildScrollView(
            controller: scroll,
            child: Column(
              children: [
                const SizedBox(height: 40),
                TracePad(letter: alif, semanticsLabel: 'Trace Alif', onComplete: () => done++),
                const SizedBox(height: 400),
              ],
            ),
          ),
        ),
      );
      await drag(tester, alif.strokes.single);
      expect(scroll.offset, 0, reason: 'the page did not move');
      expect(done, 1);
    });

    testWidgets('is 280 square on a phone', (tester) async {
      await pumpMd(tester, TracePad(letter: alif, semanticsLabel: 'Trace', onComplete: () {}));
      expect(tester.getSize(find.byType(TracePad)), const Size(280, 280));
    });
  });
}
