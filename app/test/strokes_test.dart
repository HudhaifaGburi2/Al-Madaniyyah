// strokes.json gives Trace it a guide for every letter of the alphabet, in the
// format the app reads (tracker P0-14). Writing order is the teacher's check, on
// docs/strokes-contact-sheet.png (made by test/strokes_sheet_test.dart).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/strokes.dart';
import 'package:madaniyyah/lesson/tracing.dart';

Map<String, LetterStrokes> _strokes() => LetterStrokes.parseFile(File('assets/content/strokes.json').readAsStringSync());

void main() {
  test('strokes.json parses', () {
    expect(_strokes, returnsNormally);
  });

  test('every letter of Bab 1 lesson 1 has strokes', () {
    final sample = json.decode(File('assets/content/bab1-letters.json').readAsStringSync()) as Map<String, dynamic>;
    final letters = [
      for (final page in sample['pages'] as List)
        for (final item in (page as Map<String, dynamic>)['items'] as List)
          if ((item as Map<String, dynamic>)['kind'] == 'letter') item['text'] as String,
    ];
    expect(letters, hasLength(28));
    final strokes = _strokes();
    expect(
      [
        for (final l in letters)
          if (!strokes.containsKey(l)) l,
      ],
      isEmpty,
      reason: 'letters with no strokes',
    );
  });

  test('a finger that follows the guide finishes every letter on a phone pad', () {
    for (final MapEntry(key: letter, value: s) in _strokes().entries) {
      final session = TraceSession(letter: s, side: 280);
      for (final stroke in session.strokes) {
        final line = [
          stroke.first,
          for (var i = 1; i < stroke.length; i++)
            for (var t = 1; t <= 8; t++) Offset.lerp(stroke[i - 1], stroke[i], t / 8)!,
        ];
        expect(session.trace(line), isTrue, reason: '$letter, stroke ${session.strokeIndex + 1}');
      }
      for (final dot in session.dots) {
        expect(session.tapDot(dot), isTrue, reason: '$letter: each dot takes its own tap');
      }
      expect(session.complete, isTrue, reason: letter);
    }
  });

  test('each letter has the dots it is written with, side by side ones right to left', () {
    const dots = {
      'ب': 1,
      'ت': 2,
      'ث': 3,
      'ج': 1,
      'خ': 1,
      'ذ': 1,
      'ز': 1,
      'ش': 3,
      'ض': 1,
      'ظ': 1,
      'غ': 1,
      'ف': 1,
      'ق': 2,
      'ن': 1,
      'ي': 2,
      'ة': 2,
    };
    for (final MapEntry(key: letter, value: s) in _strokes().entries) {
      expect(s.dots, hasLength(dots[letter.replaceAll('ـ', '')] ?? 0), reason: letter);
      if (s.dots.length > 1) expect(s.dots[0].dx, greaterThan(s.dots[1].dx), reason: '$letter: the right dot first');
    }
  });

  // Tracker P1-20: Trace it checks enough to count as traced.
  group('a trace has to be traced', () {
    test('a single touch, anywhere on a guide, never finishes a stroke of any letter', () {
      for (final MapEntry(key: letter, value: s) in _strokes().entries) {
        final guides = TraceSession(letter: s, side: 280).strokes;
        for (var i = 0; i < guides.length; i++) {
          for (final point in guides[i]) {
            // A fresh session at stroke i, so each stroke is tried on its own.
            final session = TraceSession(letter: s, side: 280);
            for (var j = 0; j < i; j++) {
              session.trace(_follow(guides[j]));
            }
            expect(session.trace([point]), isFalse, reason: '$letter stroke ${i + 1}: a touch at $point');
            expect(session.trace([point, point + const Offset(4, 3)]), isFalse, reason: '$letter stroke ${i + 1}: a 5px wiggle');
          }
        }
      }
    });

    test('a pair or three of dots side by side are separate targets: one spot tapped twice is one dot', () {
      for (final MapEntry(key: letter, value: s) in _strokes().entries) {
        if (s.dots.length < 2) continue;
        final session = TraceSession(letter: s, side: 280);
        for (final g in session.strokes) {
          session.trace(_follow(g));
        }
        final first = session.dots.first;
        expect(session.tapDot(first), isTrue, reason: letter);
        expect(session.tapDot(first), isFalse, reason: '$letter: the same spot again is not the next dot');
        // Between two dots, a tap belongs to the nearer one only.
        final between = Offset.lerp(session.dots[0], session.dots[1], .3)!;
        expect(session.tapDot(between), isFalse, reason: '$letter: nearer the dot already tapped');
        for (final d in session.dots.skip(1)) {
          expect(session.tapDot(d), isTrue, reason: '$letter: each dot on its own');
        }
        expect(session.complete, isTrue, reason: letter);
      }
    });
  });
}

/// A finger following [guide] closely, point by point.
List<Offset> _follow(List<Offset> guide) => [
  guide.first,
  for (var i = 1; i < guide.length; i++)
    for (var t = 1; t <= 8; t++) Offset.lerp(guide[i - 1], guide[i], t / 8)!,
];
