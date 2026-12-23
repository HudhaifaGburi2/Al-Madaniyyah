// Loads the bundled lesson content once at start-up (lessons work offline).
import 'dart:convert';

import 'package:flutter/services.dart';

import '../lesson/levels.dart';
import 'model.dart';
import 'strokes.dart';

class ContentLibrary {
  ContentLibrary({required this.sections, required this.strokes, List<Bab>? babs})
    : babs = babs ?? _oneBab(sections),
      _levels = {for (final s in sections) s.id: buildLevels(s)} {
    final ids = <String>{};
    for (final s in sections) {
      if (!ids.add(s.id)) throw FormatException('section id "${s.id}" is used twice');
    }
    for (final s in sections) {
      for (final i in s.items) {
        for (final a in i.alike) {
          if (itemById(a) == null) throw FormatException('section ${s.id} item ${i.id}: no item "$a" to compare it with');
        }
      }
    }
    for (final b in this.babs) {
      for (final l in b.lessons) {
        if (l.sectionId != null && !ids.contains(l.sectionId)) {
          throw FormatException('bab ${b.number} lesson ${l.number}: no section "${l.sectionId}"');
        }
      }
    }
  }

  /// Content with no list of babs (tests, previews) is one bab with a lesson per section.
  static List<Bab> _oneBab(List<Section> sections) => [
    Bab(
      number: 1,
      nameAr: 'الباب الأول',
      titleAr: sections.isEmpty ? '' : sections.first.titleAr,
      lessons: [for (final (i, s) in sections.indexed) BabLesson(number: i + 1, titleAr: s.titleAr, sectionId: s.id)],
    ),
  ];

  /// The book's babs, in order: the gates on the hill.
  final List<Bab> babs;

  Section? sectionById(String? id) => sections.where((s) => s.id == id).firstOrNull;

  /// Sections in book order.
  final List<Section> sections;

  /// Tracing strokes per bare letter.
  final Map<String, LetterStrokes> strokes;
  final Map<String, List<LevelPlan>> _levels;

  List<LevelPlan> levelsFor(String sectionId) => _levels[sectionId] ?? const [];

  /// An item by its id alone, for [Item.alike].
  Item? itemById(String id) {
    for (final s in sections) {
      for (final i in s.items) {
        if (i.id == id) return i;
      }
    }
    return null;
  }

  /// The item saved under a progress key `section/page/item`, if the content still has it.
  ({Section section, BookPage page, Item item})? itemByKey(String key) {
    final parts = key.split('/');
    if (parts.length != 3) return null;
    for (final s in sections) {
      if (s.id != parts[0]) continue;
      for (final p in s.pages) {
        if (p.id != parts[1]) continue;
        for (final i in p.items) {
          if (i.id == parts[2]) return (section: s, page: p, item: i);
        }
      }
    }
    return null;
  }

  /// The progress key for an item: `section/page/item`.
  static String keyOf(String sectionId, String pageId, Item item) => '$sectionId/$pageId/${item.id}';

  static const _root = 'assets/content';

  static Future<ContentLibrary> load(AssetBundle bundle) async {
    final index = json.decode(await bundle.loadString('$_root/index.json')) as Map<String, dynamic>;
    if (index['format'] != contentFormatVersion) {
      throw FormatException('content index format ${index['format']} is not supported');
    }
    final sections = [
      for (final file in (index['sections'] as List).cast<String>())
        Section.fromJson(json.decode(await bundle.loadString('$_root/$file')) as Map<String, dynamic>),
    ];
    final strokes = LetterStrokes.parseFile(await bundle.loadString('$_root/strokes.json'));
    final babs = [for (final b in (index['babs'] as List? ?? const []).cast<Map<String, dynamic>>()) Bab.fromJson(b)];
    return ContentLibrary(sections: sections, strokes: strokes, babs: babs.isEmpty ? null : babs);
  }
}
