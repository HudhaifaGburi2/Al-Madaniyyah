import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/model.dart';
import 'package:madaniyyah/content/strokes.dart';
import 'package:madaniyyah/lesson/levels.dart';
import 'package:madaniyyah/lesson/scoring.dart';
import 'package:madaniyyah/lesson/steps.dart';
import 'package:madaniyyah/progress/progress_store.dart';

const _letters = [
  ['alif', 'ا', 'Alif'],
  ['ba', 'ب', 'Ba'],
  ['ta', 'ت', 'Ta'],
  ['tha', 'ث', 'Tha'],
  ['jim', 'ج', 'Jim'],
  ['hha', 'ح', 'Ḥa'],
  ['kha', 'خ', 'Kha'],
  ['dal', 'د', 'Dal'],
];

Map<String, dynamic> _item(List<String> l) => {
  'id': l[0],
  'text': l[1],
  'kind': 'letter',
  'names': {'en': l[2]},
};

Map<String, dynamic> _sectionJson({List<List<List<String>>>? pages, Object format = 1}) => {
  'format': format,
  'id': 'letters',
  'order': 1,
  'title': {'ar': 'الحروف الهجائية'},
  'sample': true,
  'source': {'kind': 'sample', 'note': 'Typed by hand until the InDesign import.'},
  'pages': [
    for (final (i, items) in (pages ?? [_letters.sublist(0, 7), _letters.sublist(7)]).indexed)
      {
        'id': 'p${i + 1}',
        'number': i + 1,
        'items': [for (final l in items) _item(l)],
      },
  ],
};

void main() {
  group('content format', () {
    test('parses a section with its pages and items in book order', () {
      final s = Section.fromJson(_sectionJson());
      expect(s.id, 'letters');
      expect(s.titleAr, 'الحروف الهجائية');
      expect(s.sample, isTrue);
      expect(s.pages.map((p) => p.number), [1, 2]);
      expect(s.items.map((i) => i.text).join(), 'ابتثجحخد');
      expect(s.items.first.kind, ItemKind.letter);
    });

    test('an item name falls back to English, then to its own text', () {
      final s = Section.fromJson(_sectionJson());
      expect(s.items[1].nameFor(const Locale('fr')), 'Ba');
      final bare = Item.fromJson({'id': 'x', 'text': 'ق', 'kind': 'letter'});
      expect(bare.nameFor(const Locale('fr')), 'ق');
    });

    test('rejects an unknown format version', () {
      expect(() => Section.fromJson(_sectionJson(format: 2)), throwsFormatException);
    });

    test('rejects two items with the same id', () {
      final json = _sectionJson(
        pages: [
          [_letters[0], _letters[0]],
        ],
      );
      expect(() => Section.fromJson(json), throwsFormatException);
    });

    test('rejects an item placed outside its page', () {
      final json = _sectionJson(
        pages: [
          [_letters[0]],
        ],
      );
      ((json['pages'] as List)[0]['items'] as List)[0]['box'] = [0.5, 0.5, 0.7, 0.1];
      expect(() => Section.fromJson(json), throwsFormatException);
    });

    test('keeps where an item sits on the page, as fractions of the page', () {
      final json = _sectionJson(
        pages: [
          [_letters[0]],
        ],
      );
      ((json['pages'] as List)[0]['items'] as List)[0]['box'] = [0.1, 0.2, 0.3, 0.4];
      final box = Section.fromJson(json).items.single.box!;
      expect([box.left, box.top, box.width, box.height], [0.1, 0.2, 0.3, 0.4]);
    });

    test('the bundled sample is marked as a sample and holds the 28 letters from alif to ya', () {
      final index = json.decode(File('assets/content/index.json').readAsStringSync()) as Map<String, dynamic>;
      final files = (index['sections'] as List).cast<String>();
      expect(files, ['sample-letters.json']);
      final s = Section.fromJson(json.decode(File('assets/content/${files.single}').readAsStringSync()) as Map<String, dynamic>);
      expect(s.sample, isTrue);
      expect(s.source.kind, 'sample');
      expect(s.items.map((i) => i.text).join(), 'ابتثجحخدذرزسشصضطظعغفقكلمنهوي');
      expect(s.items.every((i) => i.names.containsKey('en') && i.names.containsKey('ar')), isTrue);
    });

    test('letter strokes parse, and ب has one stroke and one dot inside the square', () {
      final strokes = LetterStrokes.parseFile(File('assets/content/strokes.json').readAsStringSync());
      expect(strokes.keys, containsAll(['ا', 'ب', 'ت']));
      final ba = strokes['ب']!;
      expect(ba.strokes, hasLength(1));
      expect(ba.dots, hasLength(1));
      for (final p in [...ba.strokes.expand((s) => s), ...ba.dots]) {
        expect(p.dx, inInclusiveRange(0, 1));
        expect(p.dy, inInclusiveRange(0, 1));
      }
    });
  });

  group('levels', () {
    test('each page splits into levels of at most 4 items, as even as possible', () {
      final levels = buildLevels(Section.fromJson(_sectionJson()));
      expect(levels.map((l) => l.items.length), [4, 3, 1]);
      expect(levels.map((l) => l.pageId), ['p1', 'p1', 'p2']);
      expect(levels.map((l) => l.number), [1, 2, 3]);
    });

    test('a level is known by its content, so a content update never marks unseen letters done', () {
      final before = buildLevels(Section.fromJson(_sectionJson()));
      expect(before.first.id, 'letters/p1/alif+ba+ta+tha');
      // The teacher moves dal up to page 1: page 1's second level now holds other
      // letters and must not inherit stars earned on the old ones.
      final after = buildLevels(
        Section.fromJson(
          _sectionJson(
            pages: [
              _letters.sublist(0, 8),
              [
                ['ra', 'ر', 'Ra'],
              ],
            ],
          ),
        ),
      );
      expect(after.first.items.map((i) => i.id), ['alif', 'ba', 'ta', 'tha']);
      expect(after.first.id, before.first.id, reason: 'the same letters keep their stars');
      expect(after[1].id, isNot(before[1].id), reason: 'different letters start fresh');
    });
  });

  group('steps', () {
    late Section section;
    late LevelPlan level;
    const strokes = {
      'ا': LetterStrokes(
        strokes: [
          [Offset(.5, .1), Offset(.5, .9)],
        ],
        dots: [],
      ),
    };
    setUpAll(() {
      section = Section.fromJson(_sectionJson());
      level = buildLevels(section).first; // alif, ba, ta, tha
    });

    test('Listen then Find it for each item, Trace it for letters with strokes, then a review round', () {
      final steps = buildSteps(level, section, strokes, Random(1));
      final names = steps.map((s) => '${s.runtimeType}:${s.item.id}').toList();
      expect(names, [
        'ListenStep:alif',
        'FindStep:alif',
        'ListenStep:ba',
        'FindStep:ba',
        'ListenStep:ta',
        'FindStep:ta',
        'ListenStep:tha',
        'FindStep:tha',
        'TraceStep:alif',
      ]);
      final review = buildReview(level: level, section: section, missedHere: const [], count: reviewCount(level), random: Random(1));
      expect(review.map((s) => s.item.id).toSet(), {'alif', 'ba', 'ta', 'tha'}, reason: 'every letter comes back once');
    });

    test('Find it offers the item and two others from the section, all different', () {
      for (final seed in [1, 2, 3, 4, 5]) {
        final finds = [
          ...buildSteps(level, section, strokes, Random(seed)).whereType<FindStep>(),
          ...buildReview(level: level, section: section, missedHere: const [], count: reviewCount(level), random: Random(seed)),
        ];
        for (final f in finds) {
          expect(f.choices, hasLength(3));
          expect(f.choices, contains(f.item));
          expect(f.choices.map((c) => c.text).toSet(), hasLength(3));
          expect(f.choices.every(section.items.contains), isTrue);
        }
      }
    });

    for (final size in [1, 2, 3, 4]) {
      test('a level of $size: one miss still earns 2 stars, none earns 3', () {
        final s = Section.fromJson(_sectionJson(pages: [_letters.sublist(0, size), _letters.sublist(size)]));
        final l = buildLevels(s).first;
        final checked = buildSteps(l, s, strokes, Random(1)).where((x) => x.isChecked).length + reviewCount(l);
        expect(starsFor(firstTryRight: checked, checked: checked), 3);
        expect(starsFor(firstTryRight: checked - 1, checked: checked), 2);
      });
    }
  });

  group('stars', () {
    test('3 for 90% right first try, 2 for 70%, otherwise 1 for finishing', () {
      expect(starsFor(firstTryRight: 9, checked: 10), 3);
      expect(starsFor(firstTryRight: 8, checked: 10), 2);
      expect(starsFor(firstTryRight: 7, checked: 10), 2);
      expect(starsFor(firstTryRight: 6, checked: 10), 1);
      expect(starsFor(firstTryRight: 0, checked: 3), 1);
      expect(starsFor(firstTryRight: 0, checked: 0), 3);
    });

    test('a replay can raise stars but never lower them', () {
      final store = ProgressStore.memory();
      store.recordLevel('letters-1', 2);
      store.recordLevel('letters-1', 1);
      expect(store.starsFor('letters-1'), 2);
      store.recordLevel('letters-1', 3);
      expect(store.starsFor('letters-1'), 3);
      expect(store.starsFor('letters-2'), isNull);
    });
  });
}
