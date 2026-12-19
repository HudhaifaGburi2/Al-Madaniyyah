// Content that is wrong fails when it loads, not later in front of a child
// (tracker P0-20 item 2).
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/content/model.dart';

Map<String, dynamic> _section({String id = 'letters', List<Map<String, dynamic>>? pages}) => {
  'format': contentFormatVersion,
  'id': id,
  'order': 1,
  'title': {'ar': 'الحروف'},
  'source': {'kind': 'sample'},
  'pages':
      pages ??
      [
        {
          'id': 'p1',
          'number': 1,
          'items': [_item()],
        },
      ],
};

Map<String, dynamic> _item({String id = 'ba', Object? names, Object? audio}) => {
  'id': id,
  'text': 'ب',
  'kind': 'letter',
  'names': names ?? {'en': 'Ba'},
  'audio': audio ?? {'r1': 'assets/audio/r1/ba.m4a'},
};

Matcher _fails(String part) => throwsA(isA<FormatException>().having((e) => e.message, 'message', contains(part)));

void main() {
  test('good content loads', () {
    expect(Section.fromJson(_section()).items.single.audio['r1'], 'assets/audio/r1/ba.m4a');
  });

  test('a name that is not text fails at load', () {
    final s = _section(
      pages: [
        {
          'id': 'p1',
          'number': 1,
          'items': [
            _item(names: {'en': 3}),
          ],
        },
      ],
    );
    expect(() => Section.fromJson(s), _fails('names'));
  });

  test('an audio entry that is not a path fails at load', () {
    final s = _section(
      pages: [
        {
          'id': 'p1',
          'number': 1,
          'items': [
            _item(audio: {'r1': null}),
          ],
        },
      ],
    );
    expect(() => Section.fromJson(s), _fails('audio'));
    final empty = _section(
      pages: [
        {
          'id': 'p1',
          'number': 1,
          'items': [
            _item(audio: {'r1': ''}),
          ],
        },
      ],
    );
    expect(() => Section.fromJson(empty), _fails('audio'));
  });

  test('a page id used twice in a section fails at load', () {
    final s = _section(
      pages: [
        {
          'id': 'p1',
          'number': 1,
          'items': [_item(id: 'a')],
        },
        {
          'id': 'p1',
          'number': 2,
          'items': [_item(id: 'b')],
        },
      ],
    );
    expect(() => Section.fromJson(s), _fails('page id "p1"'));
  });

  test('a section id used twice in the library fails at load', () {
    final a = Section.fromJson(_section());
    final b = Section.fromJson(_section());
    expect(() => ContentLibrary(sections: [a, b], strokes: const {}), _fails('section id "letters"'));
  });
}
