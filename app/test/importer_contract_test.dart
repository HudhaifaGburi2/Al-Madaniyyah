// The importer (tools/importer, tracker P0-10) writes section files the app must
// load. Its test suite keeps the file it expects to write for the synthetic
// package; this test loads that same file through the app's own rules, so a
// change on either side that breaks the other fails here.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/content/model.dart';
import 'package:madaniyyah/lesson/levels.dart';
import 'package:madaniyyah/lesson/steps.dart';

const _expected = '../tools/importer/tests/fixtures/expected/section.json';

void main() {
  late Map<String, dynamic> json;
  setUpAll(() => json = jsonDecode(File(_expected).readAsStringSync()) as Map<String, dynamic>);

  test('the importer\'s section file loads with the app\'s rules', () {
    final s = Section.fromJson(json);
    expect(s.id, 'synthetic-test');
    expect(s.sample, isFalse);
    expect(s.source.kind, 'indesign');
    expect(s.source.note, contains('SYNTHETIC'), reason: 'never mistaken for book content');
    expect(s.pages.map((p) => p.items.length), [11, 10]);
    for (final p in s.pages) {
      expect(p.image, 'assets/pages/synthetic-test/${p.id}.webp');
      expect(p.size, isNotNull);
      expect(p.items.every((i) => i.box != null), isTrue, reason: 'every item can be tapped on the page');
    }
    expect(s.items.map((i) => i.kind).toSet(), containsAll([ItemKind.letter, ItemKind.syllable]));
  });

  test('its items make levels a child can play', () {
    final s = Section.fromJson(json);
    final library = ContentLibrary(sections: [s], strokes: const {});
    final levels = library.levelsFor(s.id);
    expect(levels, isNotEmpty);
    expect(levels.expand((l) => l.items).length, s.items.length, reason: 'every item is in exactly one level');
    for (final l in levels) {
      final steps = buildSteps(l, s, library.strokes, Random(1));
      expect(steps.whereType<FindStep>().every((f) => f.choices.length == findChoices), isTrue);
    }
    final first = s.pages.first.items.first;
    expect(library.itemByKey(ContentLibrary.keyOf(s.id, s.pages.first.id, first))?.item, first);
  });

  test('the app still refuses what the importer must never write', () {
    Map<String, dynamic> copy() => jsonDecode(jsonEncode(json)) as Map<String, dynamic>;
    // A page may be only pictures, but a section with nothing to learn would be
    // a world with no levels on the map.
    final noItems = copy();
    for (final p in noItems['pages'] as List) {
      p['items'] = <Object>[];
    }
    expect(() => Section.fromJson(noItems), throwsA(isFormatException.having((e) => e.message, 'message', contains('no items'))));
    final oneEmptyPage = copy();
    ((oneEmptyPage['pages'] as List).last as Map)['items'] = <Object>[];
    expect(Section.fromJson(oneEmptyPage).pages.last.items, isEmpty);
    final outside = copy();
    ((outside['pages'] as List).first['items'] as List).first['box'] = [0.9, 0.1, 0.5, 0.1];
    expect(() => Section.fromJson(outside), throwsFormatException);
  });
}
