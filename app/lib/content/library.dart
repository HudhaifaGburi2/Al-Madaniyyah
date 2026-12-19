// Loads the bundled lesson content once at start-up (lessons work offline).
import 'dart:convert';

import 'package:flutter/services.dart';

import '../lesson/levels.dart';
import 'model.dart';
import 'strokes.dart';

class ContentLibrary {
  ContentLibrary({required this.sections, required this.strokes}) : _levels = {for (final s in sections) s.id: buildLevels(s)} {
    final ids = <String>{};
    for (final s in sections) {
      if (!ids.add(s.id)) throw FormatException('section id "${s.id}" is used twice');
    }
  }

  /// Sections in book order: one world each on the map.
  final List<Section> sections;

  /// Tracing strokes per bare letter.
  final Map<String, LetterStrokes> strokes;
  final Map<String, List<LevelPlan>> _levels;

  List<LevelPlan> levelsFor(String sectionId) => _levels[sectionId] ?? const [];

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
    return ContentLibrary(sections: sections, strokes: strokes);
  }
}
