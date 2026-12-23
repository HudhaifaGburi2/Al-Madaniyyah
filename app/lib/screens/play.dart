// Opening a level, the same way from the hill, a lesson and Practise: the daily time
// is checked first, a new sticker gets its moment after, and a child who wants the
// next letter goes straight on to it.
import 'package:material_ui/material_ui.dart';

import '../audio/lesson_audio.dart';
import '../content/library.dart';
import '../content/model.dart';
import '../design/components/letter_tile.dart';
import '../design/components/md_components.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../lesson/levels.dart';
import '../lesson/steps.dart';
import '../progress/progress_store.dart';
import '../progress/review.dart';
import '../progress/rewards.dart';
import '../tutor/tutor_lines.dart';
import 'family_screen.dart';
import 'level_screen.dart';
import 'parent_screen.dart';
import 'sticker_moment_screen.dart';

class Play {
  const Play({required this.content, required this.progress, required this.audio, this.tutorLines});
  final ContentLibrary content;
  final ProgressStore progress;
  final LessonAudio audio;
  final TutorLines? tutorLines;

  /// The letters read together in one session, group by group; none without the tutor's lines.
  List<List<LevelPlan>> familyGroupsOf(Section section) =>
      tutorLines == null ? const [] : familyGroups(section, content.levelsFor(section.id));

  bool familyDone(List<LevelPlan> group) => progress.active.families.contains(group.first.id);

  /// The group that [level] ends, when its family session has not been held yet.
  List<LevelPlan>? _groupEndedBy(Section section, LevelPlan level) {
    final group = familyGroupsOf(section).where((g) => g.last.id == level.id).firstOrNull;
    return group == null || familyDone(group) ? null : group;
  }

  /// Reading a group's letters with the family, then going over them again.
  Future<void> openFamily(BuildContext context, Section section, List<LevelPlan> group) async {
    final letters = <String, List<Item>>{};
    for (final l in group) {
      (letters[l.letter!.letter] ??= []).addAll(l.distinct);
    }
    final readTogether = await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => FamilyScreen(
          letters: letters,
          lines: tutorLines!,
          audio: audio,
          childName: progress.active.nickname,
          girl: progress.active.girl == true,
        ),
      ),
    );
    if (readTogether != true) return;
    progress.recordFamily(group.first.id);
    if (context.mounted) await review(context, section, group);
  }

  /// About this many items make a review.
  static const _reviewItems = 6;

  /// The group's letters again: hear, find and draw each a little. Of a letter with many
  /// shapes, a few come back, different ones each time.
  Future<void> review(BuildContext context, Section section, List<LevelPlan> group) {
    final page = section.pages.firstWhere((p) => p.id == group.first.pageId);
    final each = (_reviewItems / group.length).ceil();
    return open(
      context,
      section,
      practicePlan([
        for (final l in group)
          for (final item in (l.distinct..shuffle()).take(each)) (l.keyFor(item), (section: section, page: page, item: item)),
      ]),
      practice: true,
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

  Future<void> open(BuildContext context, Section section, LevelPlan level, {bool practice = false}) async {
    final t = L10n.of(context);
    final locale = Localizations.localeOf(context);
    final levels = content.levelsFor(section.id);
    LevelPlan? now = level;
    while (now != null) {
      if (_restTime) return _showRest(context);
      final at = levels.indexOf(now);
      final next = !practice && at >= 0 && at + 1 < levels.length ? levels[at + 1] : null;
      final row = practice ? null : _groupEndedBy(section, now);
      final nextLabel = row != null
          ? t.nextLetter(t.familySession)
          : next?.letter != null
          ? t.nextLetter(next!.letter!.nameFor(locale))
          : null;
      final before = earnedStickers(facts(context));
      final route = MaterialPageRoute<bool>(
        builder: (_) => LevelScreen(
          level: now!,
          section: section,
          content: content,
          progress: progress,
          audio: audio,
          practice: practice,
          nextLabel: nextLabel,
        ),
      );
      final goOn = await Navigator.of(context).push(route) ?? false;
      // The level stops its sound as it is taken down; wait until it is gone, so
      // that stop cannot cut the sticker's chime.
      await route.completed;
      await WidgetsBinding.instance.endOfFrame;
      if (!context.mounted) return;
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
        if (!context.mounted) return;
      }
      if (goOn && row != null) return openFamily(context, section, row);
      now = goOn ? next : null;
    }
  }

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
