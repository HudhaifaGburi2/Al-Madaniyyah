// Opening a level, the same way from the hill, a lesson and Practise: the daily time
// is checked first, a new sticker gets its moment after, and a child who wants the
// next letter goes straight on to it.
import 'package:material_ui/material_ui.dart';

import '../audio/lesson_audio.dart';
import '../content/library.dart';
import '../content/model.dart';
import '../design/components/letter_tile.dart';
import '../design/components/md_components.dart';
import '../design/locales.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../lesson/levels.dart';
import '../lesson/steps.dart';
import '../progress/progress_store.dart';
import '../progress/review.dart';
import '../progress/rewards.dart';
import '../tutor/family_session.dart';
import '../tutor/tutor_lines.dart';
import 'bab_done_screen.dart';
import 'family_screen.dart';
import 'farm_screen.dart';
import 'gift_moment_screen.dart';
import 'habits_screen.dart';
import 'level_screen.dart';
import 'parent_screen.dart';
import 'sticker_moment_screen.dart';

class Play {
  const Play({required this.content, required this.progress, required this.audio, this.tutorLines});
  final ContentLibrary content;
  final ProgressStore progress;
  final LessonAudio audio;
  final TutorLines? tutorLines;

  /// The fourth step of a letter: listen, find, draw, family (Hg, 2026-12-23).
  bool hasFamily(Section section) => tutorLines != null && section.method.family;

  bool familyMet(LevelPlan level) => progress.active.families.contains(level.id);

  /// The letters gone over again together, row by row.
  List<List<LevelPlan>> reviewGroupsOf(Section section) => reviewGroups(section, content.levelsFor(section.id));

  /// The row that [level] ends, when it has not been gone over yet.
  List<LevelPlan>? _rowEndedBy(Section section, LevelPlan level) {
    final row = reviewGroupsOf(section).where((g) => g.last.id == level.id).firstOrNull;
    return row == null || progress.active.reviews.contains(row.first.id) ? null : row;
  }

  /// The session to show on the hill: that of a drawn letter the family has not sat over
  /// yet, or else, still locked, that of the letter the child is learning (Hg, 2026-12-23:
  /// no family session before the letter is drawn).
  ({Section section, LevelPlan level, bool open})? get familyNow {
    for (final s in content.sections.where(hasFamily)) {
      for (final l in content.levelsFor(s.id)) {
        if (progress.isDone(l.id) && !familyMet(l)) return (section: s, level: l, open: true);
      }
    }
    final now = current;
    if (now == null || !hasFamily(now.$1)) return null;
    return (section: now.$1, level: now.$2, open: progress.settings.allOpen);
  }

  /// Family sessions held in a lesson, and all it has.
  (int, int) familiesIn(Section section) {
    if (!hasFamily(section)) return (0, 0);
    final levels = content.levelsFor(section.id);
    return (levels.where(familyMet).length, levels.length);
  }

  /// What a family can read together at [level]: its own shapes, and those of up to three
  /// letters before it while they fit the screen.
  static const _familyLetters = 4, _familyItems = 8;
  List<Item> _knownAt(List<LevelPlan> levels, int at) {
    var items = levels[at].distinct;
    for (var i = at - 1; i >= 0 && i > at - _familyLetters; i--) {
      if (items.length + levels[i].distinct.length > _familyItems) break;
      items = [...levels[i].distinct, ...items];
    }
    return items;
  }

  /// The child, a grown-up and the tutor over one letter.
  Future<void> openFamily(BuildContext context, Section section, LevelPlan level) async {
    final levels = content.levelsFor(section.id);
    final at = levels.indexWhere((l) => l.id == level.id);
    final known = _knownAt(levels, at);
    // A game about several letters waits until there are some.
    final games = [
      for (final g in section.method.familyGames)
        if (!FamilySession.withAll.contains(g) || known.length > level.distinct.length || level.distinct.length > 2) g,
    ];
    final company = await Navigator.of(context).push(
      MaterialPageRoute<Set<FamilyMember>>(
        builder: (_) => FamilyScreen(
          letter: level.letter!.letter,
          items: level.distinct,
          known: known,
          game: games.isEmpty ? 'draw' : games[at % games.length],
          // The tutor introduces itself once, and remembers who sat here last.
          first: progress.active.families.isEmpty,
          company: progress.active.company.values.lastOrNull ?? const {},
          lines: tutorLines!,
          audio: audio,
          childName: progress.active.nickname,
          girl: progress.active.girl == true,
        ),
      ),
    );
    if (company != null) progress.recordFamily(level.id, company);
  }

  /// About this many items make a review.
  static const _reviewItems = 6;

  /// The group's letters again: hear, find and draw each a little. Of a letter with many
  /// shapes, a few come back, different ones each time.
  Future<bool> review(BuildContext context, Section section, List<LevelPlan> group, {String? nextLabel}) {
    final page = section.pages.firstWhere((p) => p.id == group.first.pageId);
    final each = (_reviewItems / group.length).ceil();
    return _playLevel(
      context,
      section,
      practicePlan([
        for (final l in group)
          for (final item in (l.distinct..shuffle()).take(each)) (l.keyFor(item), (section: section, page: page, item: item)),
      ]),
      practice: true,
      nextLabel: nextLabel,
    );
  }

  RewardFacts facts(BuildContext context) =>
      rewardFactsFor(progress, content, firstDayOfWeek: MaterialLocalizations.of(context).firstDayOfWeekIndex);

  /// The first level not done yet, in book order: the glowing one.
  (Section, LevelPlan)? get current {
    for (final s in content.sections) {
      for (final l in content.levelsFor(s.id)) {
        if (!progress.isDone(l.id)) return (s, l);
      }
    }
    return null;
  }

  LevelState stateOf(LevelPlan l) => progress.isDone(l.id)
      ? LevelState.done
      : l.id == current?.$2.id
      ? LevelState.current
      : progress.settings.allOpen
      ? LevelState.open
      : LevelState.locked;

  /// The palms planted in a bab's farm, and all it has room for: one for each letter.
  (int, int) palmsOf(Bab bab) {
    final levels = [
      for (final l in bab.lessons)
        if (content.sectionById(l.sectionId) case final s?) ...content.levelsFor(s.id),
    ];
    return (levels.where((l) => progress.isDone(l.id)).length, levels.length);
  }

  /// The farm of the bab the child is in, or of the last one that is ready.
  Bab? get farmNow {
    final ready = content.babs.where((b) => b.ready);
    final now = current?.$1;
    return (now == null ? null : _placeOf(now)?.$1) ?? ready.lastOrNull;
  }

  Future<void> openFarm(BuildContext context, Bab bab) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => FarmScreen(play: this, bab: bab),
    ),
  );

  int doneIn(Section section) => content.levelsFor(section.id).where((l) => progress.isDone(l.id)).length;

  /// What the tutor brings back today (smart review, P1-23): up to 3 due items,
  /// all from the lesson of the first, so the choices stay in one lesson.
  List<(String, PlacedItem)> practice() {
    final found = [
      for (final key in dueItems(progress.active.items, progress.today))
        if (content.itemByKey(key) case final p?) (key, p),
    ];
    if (found.isEmpty) return const [];
    final world = found.first.$2.section.id;
    return found.where((f) => f.$2.section.id == world).take(3).toList();
  }

  Future<void> practise(BuildContext context) async {
    final items = practice();
    if (items.isNotEmpty) await open(context, items.first.$2.section, practicePlan(items), practice: true);
  }

  Future<void> openParent(BuildContext context) => openParentArea(context, progress: progress, content: content, audio: audio);

  bool get _restTime {
    final limit = progress.settings.dailyLimitMinutes;
    return limit > 0 && progress.playedToday >= Duration(minutes: limit);
  }

  /// The lesson of the bab that holds [section], and that bab.
  (Bab, int)? _placeOf(Section section) {
    for (final b in content.babs) {
      final i = b.lessons.indexWhere((l) => l.sectionId == section.id);
      if (i >= 0) return (b, i);
    }
    return null;
  }

  /// Every lesson of the bab that is in the app is finished.
  bool _babDone(Bab bab) =>
      bab.lessons.every((l) => l.sectionId == null || content.levelsFor(l.sectionId!).every((v) => progress.isDone(v.id)));

  /// Plays a level, then whatever the child asks for next: going over the row, the next
  /// letter, the next lesson, and at the end of the last one, the end of the bab.
  Future<void> open(BuildContext context, Section section, LevelPlan level, {bool practice = false}) async {
    if (practice) {
      await _playLevel(context, section, level, practice: true);
      return;
    }
    final t = L10n.of(context);
    final locale = Localizations.localeOf(context);
    final place = _placeOf(section);
    final bab = place?.$1;
    final wasDone = bab == null || _babDone(bab);
    var lesson = section;
    LevelPlan? now = level;
    while (now != null) {
      final levels = content.levelsFor(lesson.id);
      final at = levels.indexOf(now);
      var nextLesson = lesson;
      LevelPlan? next = at >= 0 && at + 1 < levels.length ? levels[at + 1] : null;
      String? label = next?.letter == null ? null : t.nextLetter(next!.letter!.nameFor(locale));
      if (next == null && bab != null) {
        final i = bab.lessons.indexWhere((l) => l.sectionId == lesson.id) + 1;
        final following = i < bab.lessons.length ? content.sectionById(bab.lessons[i].sectionId) : null;
        if (following != null) {
          nextLesson = following;
          next = content.levelsFor(following.id).firstOrNull;
          label = t.nextLetter(t.worldTitle(mdDigits(bab.lessons[i].number, MdTheme.of(context).locale)));
        }
      }
      final row = _rowEndedBy(lesson, now);
      var goOn = await _playLevel(context, lesson, now, nextLabel: row == null ? label : t.nextLetter(t.reviewRow));
      if (!context.mounted) return;
      if (goOn && row != null) {
        progress.recordReview(row.first.id);
        goOn = await review(context, lesson, row, nextLabel: label);
        if (!context.mounted) return;
      }
      if (bab != null && !wasDone && _babDone(bab)) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => BabDoneScreen(bab: bab, audio: audio, childName: progress.active.nickname, girl: progress.active.girl == true),
          ),
        );
        return;
      }
      lesson = nextLesson;
      now = goOn ? next : null;
    }
  }

  /// One level, and the sticker it earned. True when the child asks for what follows.
  Future<bool> _playLevel(BuildContext context, Section section, LevelPlan level, {bool practice = false, String? nextLabel}) async {
    if (_restTime) {
      await _showRest(context);
      return false;
    }
    final before = earnedStickers(facts(context));
    final giftsBefore = progress.active.gifts.length;
    final route = MaterialPageRoute<bool>(
      builder: (_) => LevelScreen(
        level: level,
        section: section,
        content: content,
        progress: progress,
        audio: audio,
        practice: practice,
        nextLabel: nextLabel,
        family: practice || !hasFamily(section) ? null : (context) => openFamily(context, section, level),
      ),
    );
    final goOn = await Navigator.of(context).push(route) ?? false;
    // The level stops its sound as it is taken down; wait until it is gone, so
    // that stop cannot cut the sticker's chime.
    await route.completed;
    await WidgetsBinding.instance.endOfFrame;
    if (!context.mounted) return false;
    // A sticker earned in this level gets its moment, once; never more than one
    // per level (BadgeSticker README). Any others are already in the book.
    final after = earnedStickers(facts(context));
    final fresh = [
      for (final s in Sticker.values)
        if (after.contains(s) && !before.contains(s)) s,
    ];
    if (fresh.isNotEmpty) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => StickerMomentScreen(sticker: fresh.first, audio: audio),
        ),
      );
      if (!context.mounted) return false;
    }
    // Every third letter: a fruit for the parents to give, and a healthy habit.
    final child = progress.active;
    if (child.gifts.length > giftsBefore) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => GiftMomentScreen(gift: child.gifts.last, child: child, content: content, audio: audio),
        ),
      );
    }
    return goOn;
  }

  Future<void> openHabits(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => HabitsScreen(progress: progress, audio: audio),
    ),
  );

  /// The daily time limit is up: a calm stop, no countdown, and only a grown-up can change it.
  Future<void> _showRest(BuildContext context) async {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    audio.playPrompt('restBody');
    final ask = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: md.colors.surfaceRaised,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(MdRadius.xl))),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(MdSpace.s5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(t.restTitle, style: md.text.display, textAlign: TextAlign.center),
              const SizedBox(height: MdSpace.s3),
              Text(t.restBody, style: md.text.bodyKid, textAlign: TextAlign.center),
              const SizedBox(height: MdSpace.s5),
              ChunkyButton(label: t.actionAskGrownUp, tone: ChunkyTone.neutral, onPressed: () => Navigator.pop(context, true)),
            ],
          ),
        ),
      ),
    );
    if (ask == true && context.mounted) await openParent(context);
  }
}
