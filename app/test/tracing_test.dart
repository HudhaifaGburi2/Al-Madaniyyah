import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/strokes.dart';
import 'package:madaniyyah/lesson/tracing.dart';

void main() {
  const alif = LetterStrokes(
    strokes: [
      [Offset(.5, .15), Offset(.5, .85)],
    ],
    dots: [],
  );
  const ta = LetterStrokes(
    strokes: [
      [Offset(.8, .4), Offset(.2, .4)],
    ],
    dots: [Offset(.4, .25), Offset(.6, .25)],
  );

  List<Offset> line(Offset a, Offset b, double side) => [for (var t = 0; t <= 20; t++) Offset.lerp(a, b, t / 20)! * side];

  test('a trace covering the guide is accepted', () {
    final s = TraceSession(letter: alif, side: 280);
    expect(s.trace(line(const Offset(.5, .15), const Offset(.5, .85), 280)), isTrue);
    expect(s.tracingDone, isTrue);
    expect(s.complete, isTrue);
  });

  test('a trace within 28px of the guide still counts', () {
    final s = TraceSession(letter: alif, side: 280);
    expect(s.trace(line(const Offset(.5, .15), const Offset(.5, .85), 280).map((p) => p + const Offset(24, 0)).toList()), isTrue);
  });

  test('covering under 80% of the guide is not accepted yet', () {
    final s = TraceSession(letter: alif, side: 280);
    expect(s.trace(line(const Offset(.5, .15), const Offset(.5, .6), 280)), isFalse);
    expect(s.tracingDone, isFalse);
  });

  test('after 2 tries that miss, the hint shows', () {
    final s = TraceSession(letter: alif, side: 280);
    s.trace([const Offset(10, 10), const Offset(20, 20)]);
    expect(s.showHint, isFalse);
    s.trace([const Offset(10, 10), const Offset(20, 20)]);
    expect(s.showHint, isTrue);
  });

  test('dots are tapped last, then the letter is complete', () {
    final s = TraceSession(letter: ta, side: 100);
    expect(s.tapDot(const Offset(40, 25)), isFalse, reason: 'dots wait until the stroke is traced');
    expect(s.trace(line(const Offset(.8, .4), const Offset(.2, .4), 100)), isTrue);
    expect(s.complete, isFalse);
    expect(s.tapDot(const Offset(41, 26)), isTrue);
    expect(s.tapDot(const Offset(90, 90)), isFalse);
    expect(s.tapDot(const Offset(60, 25)), isTrue);
    expect(s.complete, isTrue);
  });
}
