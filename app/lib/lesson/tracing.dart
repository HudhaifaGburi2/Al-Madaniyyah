// The forgiving rules of Trace it (design system: TracePad). A stroke is accepted
// when 80% of its guide lies within 28px of the child's line and the line is at
// least half as long as the guide, so a touch never finishes a short stroke
// (tracker P1-20). No score and no fail state: after 2 tries that miss, a hint
// shows the path. Dots come last; a tap counts for the dot nearest to it only, so
// dots side by side are separate targets.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../content/strokes.dart';

class TraceSession {
  TraceSession({
    required this.letter,
    required this.side,
    this.tolerance = 28,
    this.coverageNeeded = .8,
    this.lengthNeeded = .5,
    this.dotTolerance = 36,
  });

  final LetterStrokes letter;

  /// The pad's side in logical pixels; letter points are scaled by it.
  final double side;
  final double tolerance, coverageNeeded, lengthNeeded, dotTolerance;

  int _stroke = 0;
  int _misses = 0;
  final Set<int> _dotsTapped = {};

  List<List<Offset>> get strokes => [
    for (final s in letter.strokes) [for (final p in s) p * side],
  ];
  List<Offset> get dots => [for (final d in letter.dots) d * side];

  /// Index of the stroke to trace next; equals the stroke count once all are traced.
  int get strokeIndex => _stroke;
  bool get tracingDone => _stroke >= letter.strokes.length;
  bool get complete => tracingDone && _dotsTapped.length == letter.dots.length;
  bool get showHint => !tracingDone && _misses >= 2;
  bool isDotTapped(int i) => _dotsTapped.contains(i);

  /// Checks one finger stroke against the current guide. True when accepted.
  bool trace(List<Offset> points) {
    if (tracingDone || points.isEmpty) return false;
    final guide = strokes[_stroke];
    if (coverage(_sample(guide), points) >= coverageNeeded && _length(points) >= lengthNeeded * _length(guide)) {
      _stroke++;
      _misses = 0;
      return true;
    }
    _misses++;
    return false;
  }

  /// Taps a dot once every stroke is traced. A tap belongs to the dot nearest
  /// to it; true when that dot is within reach and not yet tapped.
  bool tapDot(Offset p) {
    if (!tracingDone) return false;
    final d = dots;
    if (d.isEmpty) return false;
    var nearest = 0;
    for (var i = 1; i < d.length; i++) {
      if ((d[i] - p).distance < (d[nearest] - p).distance) nearest = i;
    }
    if (_dotsTapped.contains(nearest) || (d[nearest] - p).distance > dotTolerance) return false;
    _dotsTapped.add(nearest);
    return true;
  }

  static double _length(List<Offset> line) {
    var total = 0.0;
    for (var i = 1; i < line.length; i++) {
      total += (line[i] - line[i - 1]).distance;
    }
    return total;
  }

  /// Share of [guide] points within [tolerance] of the child's line.
  double coverage(List<Offset> guide, List<Offset> line) {
    if (guide.isEmpty) return 1;
    var near = 0;
    for (final g in guide) {
      if (_distanceToLine(g, line) <= tolerance) near++;
    }
    return near / guide.length;
  }

  static double _distanceToLine(Offset p, List<Offset> line) {
    if (line.length == 1) return (p - line.single).distance;
    var best = double.infinity;
    for (var i = 1; i < line.length; i++) {
      best = math.min(best, _distanceToSegment(p, line[i - 1], line[i]));
    }
    return best;
  }

  static double _distanceToSegment(Offset p, Offset a, Offset b) {
    final ab = b - a;
    final len2 = ab.dx * ab.dx + ab.dy * ab.dy;
    if (len2 == 0) return (p - a).distance;
    final t = (((p - a).dx * ab.dx + (p - a).dy * ab.dy) / len2).clamp(0.0, 1.0);
    return (p - (a + ab * t)).distance;
  }

  /// Points every 4px along a polyline.
  static List<Offset> _sample(List<Offset> poly, [double step = 4]) {
    final out = <Offset>[poly.first];
    for (var i = 1; i < poly.length; i++) {
      final a = poly[i - 1], b = poly[i];
      final n = math.max(1, ((b - a).distance / step).ceil());
      for (var k = 1; k <= n; k++) {
        out.add(Offset.lerp(a, b, k / n)!);
      }
    }
    return out;
  }
}
