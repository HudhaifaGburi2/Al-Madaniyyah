// How each letter is traced: ordered strokes and its dots, in a 0 to 1 square,
// in real Arabic writing order (right to left, top to bottom) whatever the UI language.
// Printed pages don't carry stroke order, so these are drawn once per letter.
import 'dart:convert';

import 'package:flutter/widgets.dart';

@immutable
class LetterStrokes {
  const LetterStrokes({required this.strokes, required this.dots});

  /// Each stroke is a polyline, first point first.
  final List<List<Offset>> strokes;
  final List<Offset> dots;

  /// The same letter, bigger and in the middle of the square, so a small letter such
  /// as ه is as easy for a finger as a wide one.
  LetterStrokes fitted({double fill = .64, double most = 2}) {
    final all = [...strokes.expand((s) => s), ...dots];
    var r = Rect.fromPoints(all.first, all.first);
    for (final p in all) {
      r = r.expandToInclude(Rect.fromPoints(p, p));
    }
    final scale = [most, fill / r.width, fill / r.height].reduce((a, b) => a < b ? a : b);
    Offset at(Offset p) => (p - r.center) * scale + const Offset(.5, .5);
    return LetterStrokes(
      strokes: [
        for (final s in strokes) [for (final p in s) at(p)],
      ],
      dots: [for (final d in dots) at(d)],
    );
  }

  factory LetterStrokes.fromJson(Map<String, dynamic> j, String letter) {
    Offset point(Object? p) {
      if (p is! List || p.length != 2 || p.any((v) => v is! num)) {
        throw FormatException('strokes for $letter: a point must be [x, y]');
      }
      final o = Offset((p[0] as num).toDouble(), (p[1] as num).toDouble());
      if (o.dx < 0 || o.dx > 1 || o.dy < 0 || o.dy > 1) throw FormatException('strokes for $letter: $p is outside the square');
      return o;
    }

    final strokes = [
      for (final s in j['strokes'] as List) [for (final p in s as List) point(p)],
    ];
    if (strokes.isEmpty || strokes.any((s) => s.length < 2)) {
      throw FormatException('strokes for $letter: need at least one stroke of two points');
    }
    return LetterStrokes(strokes: strokes, dots: [for (final d in j['dots'] as List? ?? const []) point(d)]);
  }

  /// Parses strokes.json: {"letters": {"ب": {...}}}. Keys are the bare letter.
  static Map<String, LetterStrokes> parseFile(String source) {
    final j = json.decode(source) as Map<String, dynamic>;
    final letters = j['letters'] as Map<String, dynamic>;
    return {for (final MapEntry(:key, :value) in letters.entries) key: LetterStrokes.fromJson(value as Map<String, dynamic>, key)};
  }
}
