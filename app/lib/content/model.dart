// Lesson content as the importer writes it and the app reads it.
// The format is described in docs/content-format.md at the repo root.
import 'package:flutter/widgets.dart';

const contentFormatVersion = 1;

enum ItemKind { letter, syllable, word, ayah }

/// Where an item sits on its printed page, as fractions of the page (0 to 1).
/// Page coordinates never mirror: the book is the same in every UI language.
@immutable
class PageBox {
  const PageBox(this.left, this.top, this.width, this.height);
  final double left, top, width, height;

  factory PageBox.fromJson(Object? j, String where) {
    if (j is! List || j.length != 4 || j.any((v) => v is! num)) {
      throw FormatException('$where: box must be [left, top, width, height]');
    }
    final [l, t, w, h] = j.cast<num>().map((v) => v.toDouble()).toList();
    final inside = l >= 0 && t >= 0 && w > 0 && h > 0 && l + w <= 1.0001 && t + h <= 1.0001;
    if (!inside) throw FormatException('$where: box $j is outside the page');
    return PageBox(l, t, w, h);
  }
}

/// Where a section's content came from, so every item can be traced back to the book.
@immutable
class ContentSource {
  const ContentSource({required this.kind, this.file, this.note});
  final String kind; // 'sample' (stand-in), 'book-page' (typed from a printed page) or 'indesign' (imported)
  final String? file, note;

  factory ContentSource.fromJson(Map<String, dynamic> j) =>
      ContentSource(kind: _str(j, 'kind', 'source'), file: j['file'] as String?, note: j['note'] as String?);
}

/// One letter, syllable, word or ayah of the Qaida.
@immutable
class Item {
  const Item({
    required this.id,
    required this.text,
    required this.kind,
    this.names = const {},
    this.box,
    this.audio = const {},
    String? letter,
    this.alike = const [],
  }) : letter = letter ?? id;

  final String id;

  /// Arabic, in the Uthmani encoding the lesson font expects.
  final String text;
  final ItemKind kind;

  /// The letter this is a shape of (بـ and ـب are both "ba"); its own id when it is the letter itself.
  final String letter;

  /// Ids of items a child could take it for, from any lesson of the bab. They are offered
  /// first in Find it.
  final List<String> alike;

  /// Do both have one name? Then either is a right answer, so they are never offered together.
  bool sameName(Item other) => _name == other._name;
  String get _name => names['ar'] ?? names['en'] ?? text;

  /// The item's name per UI language code, e.g. {'en': 'Ba', 'ar': 'باء'}.
  final Map<String, String> names;
  final PageBox? box;

  /// Reciter id to audio asset path.
  final Map<String, String> audio;

  factory Item.fromJson(Map<String, dynamic> j) {
    final id = _str(j, 'id', 'item');
    final kindName = _str(j, 'kind', 'item $id');
    final kind =
        ItemKind.values.where((k) => k.name == kindName).firstOrNull ?? (throw FormatException('item $id: unknown kind "$kindName"'));
    return Item(
      id: id,
      text: _str(j, 'text', 'item $id'),
      kind: kind,
      names: _textMap(j, 'names', 'item $id'),
      box: j['box'] == null ? null : PageBox.fromJson(j['box'], 'item $id'),
      audio: _textMap(j, 'audio', 'item $id'),
      letter: j['letter'] as String?,
      alike: (j['alike'] as List? ?? const []).cast<String>(),
    );
  }

  /// The letter with its article in Arabic, as a teacher says it ("الألف"); the plain name elsewhere.
  String calledFor(Locale l) =>
      l.languageCode == 'ar' && kind == ItemKind.letter ? nameFor(l).split(' ').map((w) => 'ال$w').join(' ') : nameFor(l);

  /// The item's name in the UI language, else English, else the Arabic text itself.
  String nameFor(Locale l) => names[l.languageCode] ?? names['en'] ?? text;

  @override
  String toString() => 'Item($id)';
}

/// One printed page of the book.
@immutable
class BookPage {
  const BookPage({required this.id, required this.number, required this.items, this.image, this.size, this.levelSizes});
  final String id;
  final int number;
  final List<Item> items;

  /// Asset path of the page artwork exported from InDesign, when there is one.
  final String? image;

  /// How many items each level of this page takes, in order, when the book groups them itself
  /// (a letter's row of shapes); null leaves the usual split.
  final List<int>? levelSizes;

  /// The printed page's size (any unit); gives the page's shape before its artwork loads.
  final Size? size;

  factory BookPage.fromJson(Map<String, dynamic> j) {
    final id = _str(j, 'id', 'page');
    final number = j['number'];
    if (number is! int) throw FormatException('page $id: number must be a whole number');
    final size = j['size'];
    if (size != null && (size is! List || size.length != 2 || size.any((v) => v is! num || v <= 0))) {
      throw FormatException('page $id: size must be [width, height]');
    }
    final items = [for (final i in _list(j, 'items', 'page $id')) Item.fromJson(i)];
    final levels = (j['levels'] as List?)?.cast<int>();
    if (levels != null && (levels.any((n) => n < 1) || levels.fold(0, (a, b) => a + b) != items.length)) {
      throw FormatException('page $id: "levels" must add up to its ${items.length} items');
    }
    return BookPage(
      id: id,
      number: number,
      image: j['image'] as String?,
      size: size == null ? null : Size((size[0] as num).toDouble(), (size[1] as num).toDouble()),
      items: items,
      levelSizes: levels,
    );
  }
}

/// How often a child repeats a letter before moving on. These numbers live in the
/// lesson's file, so the approved teaching research changes one line there.
@immutable
class TeachingMethod {
  const TeachingMethod({
    this.listen = 1,
    this.draw = 1,
    this.reviewDraw = 1,
    this.family = false,
    this.reviewEvery = 4,
    this.familyGames = const ['draw'],
  });

  /// Times the letter is heard in Listen before Continue takes the lead.
  final int listen;

  /// Times the letter is drawn.
  final int draw;

  /// Times a letter is drawn when it comes back for review.
  final int reviewDraw;

  /// The fourth step of every level is a family session, and a review follows each row of
  /// the book's page.
  final bool family;

  /// Where a level is a whole row (a letter's shapes), the most rows gone over in one review.
  final int reviewEvery;

  /// What a family does together after reading, in turn from one letter to the next. Each is the tutor's line "fam_" and its name.
  final List<String> familyGames;
  static const knownFamilyGames = {'draw', 'teach', 'point', 'palm', 'shapes', 'search', 'show'};

  factory TeachingMethod.fromJson(Object? j, String where) {
    if (j == null) return const TeachingMethod();
    if (j is! Map<String, dynamic>) throw FormatException('$where: "method" must be a map');
    int times(String key, [int usual = 1]) {
      final v = j[key] ?? usual;
      if (v is! int || v < 1 || v > 30) throw FormatException('$where: "$key" must be a whole number from 1 to 30');
      return v;
    }

    final games = j['familyGames'] ?? const ['draw'];
    if (games is! List || games.isEmpty || !games.every(knownFamilyGames.contains)) {
      throw FormatException('$where: "familyGames" must list some of ${knownFamilyGames.join(', ')}');
    }
    return TeachingMethod(
      listen: times('listen'),
      draw: times('draw'),
      reviewDraw: times('reviewDraw'),
      family: j['family'] == true,
      reviewEvery: times('reviewEvery', 4),
      familyGames: games.cast<String>(),
    );
  }
}

/// One lesson of a bab, as named in the book. [sectionId] is null until its content is in the app.
@immutable
class BabLesson {
  const BabLesson({required this.number, required this.titleAr, this.sectionId, this.audio});
  final int number;
  final String titleAr;
  final String? sectionId;

  /// The reciter saying the lesson's title.
  final String? audio;
}

/// One of the book's 13 babs: a gate on the hill.
@immutable
class Bab {
  const Bab({required this.number, required this.nameAr, required this.titleAr, this.lessons = const [], this.audio});
  final int number;

  /// Such as "الباب الأول", and what it teaches.
  final String nameAr, titleAr;
  final List<BabLesson> lessons;

  /// The reciter saying the bab's title.
  final String? audio;

  /// A gate opens once at least one of its lessons is in the app.
  bool get ready => lessons.any((l) => l.sectionId != null);

  factory Bab.fromJson(Map<String, dynamic> j) {
    final n = j['number'] as int;
    return Bab(
      number: n,
      nameAr: _str(j, 'name', 'bab $n'),
      titleAr: _str(j, 'title', 'bab $n'),
      audio: j['audio'] as String?,
      lessons: [
        for (final l in (j['lessons'] as List? ?? const []).cast<Map<String, dynamic>>())
          BabLesson(
            number: l['number'] as int,
            titleAr: _str(l, 'title', 'bab $n lesson'),
            sectionId: l['section'] as String?,
            audio: l['audio'] as String?,
          ),
      ],
    );
  }
}

/// One section of the book: a lesson with its pages and items.
@immutable
class Section {
  const Section({
    required this.id,
    required this.order,
    required this.titleAr,
    required this.sample,
    required this.source,
    required this.pages,
    this.itemsPerLevel,
    this.method = const TeachingMethod(),
  });
  final String id;

  /// Items in one level; null leaves the usual split (lib/lesson/levels.dart).
  final int? itemsPerLevel;
  final TeachingMethod method;
  final int order;
  final String titleAr;

  /// True for content typed by hand as a stand-in, not imported from the book.
  final bool sample;
  final ContentSource source;
  final List<BookPage> pages;

  List<Item> get items => [for (final p in pages) ...p.items];

  factory Section.fromJson(Map<String, dynamic> j) {
    if (j['format'] != contentFormatVersion) {
      throw FormatException('content format ${j['format']} is not supported (expected $contentFormatVersion)');
    }
    final id = _str(j, 'id', 'section');
    final section = Section(
      id: id,
      order: j['order'] as int? ?? 0,
      titleAr: _str(j['title'] as Map<String, dynamic>? ?? const {}, 'ar', 'section $id title'),
      sample: j['sample'] == true,
      itemsPerLevel: j['itemsPerLevel'] as int?,
      method: TeachingMethod.fromJson(j['method'], 'section $id'),
      source: ContentSource.fromJson(j['source'] as Map<String, dynamic>? ?? const {'kind': 'unknown'}),
      pages: [for (final p in _list(j, 'pages', 'section $id')) BookPage.fromJson(p)],
    );
    final pageIds = <String>{};
    for (final p in section.pages) {
      if (!pageIds.add(p.id)) throw FormatException('section $id: page id "${p.id}" is used twice');
    }
    if (section.items.isEmpty) throw FormatException('section $id has no items: it would be a world with no levels');
    final seen = <String>{};
    for (final i in section.items) {
      if (!seen.add(i.id)) throw FormatException('section $id: item id "${i.id}" is used twice');
    }
    return section;
  }
}

String _str(Map<String, dynamic> j, String key, String where) {
  final v = j[key];
  if (v is! String || v.isEmpty) throw FormatException('$where: "$key" is missing');
  return v;
}

/// A map of text to text, such as names by language or audio paths by reciter.
Map<String, String> _textMap(Map<String, dynamic> j, String key, String where) {
  final v = j[key];
  if (v == null) return const {};
  if (v is! Map<String, dynamic>) throw FormatException('$where: "$key" must be a map');
  for (final MapEntry(key: k, :value) in v.entries) {
    if (value is! String || value.isEmpty) throw FormatException('$where: "$key" entry "$k" must be non-empty text');
  }
  return v.cast<String, String>();
}

List<Map<String, dynamic>> _list(Map<String, dynamic> j, String key, String where) {
  final v = j[key];
  if (v is! List) throw FormatException('$where: "$key" must be a list');
  return v.cast<Map<String, dynamic>>();
}
