// One child, for the parents (Hg, 2026-12-23): what they have finished lesson by lesson,
// what they keep missing, the fruits they earned and the healthy habits they do. Facts
// about this child only, never beside another child's.
import 'package:material_ui/material_ui.dart';

import '../audio/lesson_audio.dart';
import '../content/library.dart';
import '../design/components/green_banner.dart' show MdProgressBar;
import '../design/components/parent_progress.dart';
import '../design/components/profile_avatar.dart';
import '../design/components/round_buttons.dart';
import '../design/grove/fruit.dart';
import '../design/icons.dart';
import '../design/locales.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../lesson/levels.dart';
import '../lesson/steps.dart';
import '../progress/days.dart';
import '../progress/gifts.dart';
import '../progress/progress_store.dart';
import '../progress/review.dart';
import '../progress/streak.dart';
import 'child_editor.dart';
import 'gift_card.dart';
import 'gift_words.dart';
import 'level_screen.dart';

/// The levels of a child's book that are finished, and how many there are.
(int, int) stepsOf(ContentLibrary content, ChildProfile child, [String? sectionId]) {
  final levels = <LevelPlan>[
    for (final s in content.sections)
      if (sectionId == null || s.id == sectionId) ...content.levelsFor(s.id),
  ];
  return (levels.where((l) => child.levels.containsKey(l.id)).length, levels.length);
}

class ParentHeading extends StatelessWidget {
  const ParentHeading(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(bottom: MdSpace.s3),
    child: Semantics(header: true, child: Text(text, style: MdTheme.of(context).text.heading)),
  );
}

class ChildScreen extends StatelessWidget {
  const ChildScreen({super.key, required this.childId, required this.progress, required this.content, required this.audio});
  final String childId;
  final ProgressStore progress;
  final ContentLibrary content;
  final LessonAudio audio;

  static const playKey = Key('child-play');

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
          child: ListenableBuilder(
            listenable: progress,
            builder: (context, _) {
              final child = progress.profiles.where((p) => p.id == childId).firstOrNull;
              return child == null ? const SizedBox.shrink() : _page(context, child); // deleted: on its way out
            },
          ),
        ),
      ),
    ),
  );

  Widget _page(BuildContext context, ChildProfile child) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final name = childName(t, md.locale, progress, child);
    final firstDay = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final streak = streakOf(child.days, today: progress.today, firstDayOfWeek: firstDay);
    final week = weekStart(progress.today, firstDay);
    String digits(Object n) => mdDigits(n, md.locale);
    final (done, _) = stepsOf(content, child);
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(MdSpace.s4, MdSpace.s3, MdSpace.s4, MdSpace.s7),
      children: [
        Row(
          children: [
            MdCloseButton(label: t.actionClose, onTap: () => Navigator.of(context).pop()),
            const SizedBox(width: MdSpace.s2),
            ProfileAvatar(index: child.avatar, semanticsLabel: t.avatarName('${child.avatar}')),
            const SizedBox(width: MdSpace.s3),
            Expanded(child: Text(name, style: md.text.title)),
            IconButton(
              tooltip: t.editChild(name),
              constraints: const BoxConstraints(minWidth: MdSize.tapParent, minHeight: MdSize.tapParent),
              icon: const Icon(MdIcons.pencil),
              onPressed: () async {
                final navigator = Navigator.of(context);
                await editChild(context, progress, child);
                if (navigator.mounted && !progress.profiles.any((p) => p.id == childId)) navigator.pop();
              },
            ),
          ],
        ),
        const SizedBox(height: MdSpace.s4),
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s2, vertical: MdSpace.s4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Stat(value: digits(done), label: t.childLetters),
                _Stat(value: digits(child.levels.values.fold<int>(0, (a, b) => a + b)), label: t.childStars),
                _Stat(value: digits(child.families.length), label: t.familySessions),
                _Stat(value: digits(streak.week.where((d) => d.practised).length), label: t.childDays),
              ],
            ),
          ),
        ),
        const SizedBox(height: MdSpace.s3),
        if (child == progress.active)
          Text(
            t.playingNow,
            style: md.text.caption.copyWith(color: md.colors.brandStrong),
            textAlign: TextAlign.center,
          )
        else
          FilledButton.icon(
            key: playKey,
            onPressed: () => progress.switchTo(child.id),
            icon: const Icon(MdIcons.play),
            label: Text(t.actionPlayAs(name)),
          ),
        const SizedBox(height: MdSpace.s6),
        ParentHeading(t.lessonsProgress),
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(MdSpace.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final bab in content.babs.where((b) => b.ready))
                  for (final lesson in bab.lessons)
                    if (lesson.sectionId case final section?) _lesson(context, lesson.titleAr, stepsOf(content, child, section)),
              ],
            ),
          ),
        ),
        const SizedBox(height: MdSpace.s6),
        _Missed(progress: progress, child: child, content: content, audio: audio),
        const SizedBox(height: MdSpace.s6),
        ParentHeading(t.fruitTitle),
        if (progress.settings.giftsOn) ...[
          Text(digits(t.fruitNext(stepsPerGift - child.levels.length % stepsPerGift)), style: md.text.body),
          const SizedBox(height: MdSpace.s3),
        ],
        for (final gift in child.gifts.reversed)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: MdSpace.s3),
            child: gift.given == null
                ? GiftCard(progress: progress, content: content, child: child, gift: gift)
                : Card(
                    child: ListTile(
                      leading: FruitPicture(gift.fruit, size: MdSize.tapParent),
                      title: Text(fruitWord(t, gift.fruit), style: md.text.label),
                      subtitle: Text(t.fruitGivenOn(dayWords(context, gift.given!))),
                    ),
                  ),
          ),
        const SizedBox(height: MdSpace.s5),
        ParentHeading(t.habitsWeek),
        Card(
          child: Column(
            children: [
              for (final habit in habitsAfter(child.gifts.length))
                ListTile(
                  leading: Icon(habitIcon(habit), color: md.colors.brand),
                  title: Text(habitWord(t, habit), style: md.text.body),
                  trailing: Text(
                    digits(t.habitDays((child.habits[habit] ?? const {}).where((d) => d.compareTo(week) >= 0).length)),
                    style: md.text.caption,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _lesson(BuildContext context, String titleAr, (int, int) steps) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final (done, total) = steps;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: MdSpace.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            titleAr,
            textDirection: TextDirection.rtl,
            style: md.text.label.copyWith(fontFamily: MdFonts.cairo),
          ),
          const SizedBox(height: MdSpace.s1),
          MdProgressBar(value: total == 0 ? 0 : done / total),
          const SizedBox(height: MdSpace.s1),
          Text(t.childProgressOf(mdDigits(done, md.locale), mdDigits(total, md.locale)), style: md.text.caption),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value, label;

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    return Expanded(
      child: MergeSemantics(
        child: Column(
          children: [
            Text(value, style: md.text.heading.copyWith(color: md.colors.brand)),
            Text(label, style: md.text.caption, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _Missed extends StatelessWidget {
  const _Missed({required this.progress, required this.child, required this.content, required this.audio});
  final ProgressStore progress;
  final ChildProfile child;
  final ContentLibrary content;
  final LessonAudio audio;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final locale = Localizations.localeOf(context);
    final stars = child.levels.values.fold(0, (a, b) => a + b);
    final streak = streakOf(child.days, today: progress.today, firstDayOfWeek: MaterialLocalizations.of(context).firstDayOfWeekIndex);
    final missed = [
      for (final key in topMissed(child.items, keep: (k) => content.itemByKey(k) != null))
        if (content.itemByKey(key) case final found?) (key, found),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ParentHeading(t.progressTitle),
        ParentProgress(
          summary:
              '${t.progressSummary(mdDigits(child.levels.length, md.locale), mdDigits(stars, md.locale))}\n${mdDigits(t.streakTitle(streak.count), md.locale)}',
          items: [
            for (final (key, found) in missed)
              ProgressRow(
                glyph: found.item.text,
                name: found.item.nameFor(locale),
                status: switch (statusOf(child.items[key])) {
                  ItemStatus.mastered => MasteryStatus.mastered,
                  ItemStatus.practise => MasteryStatus.practise,
                  ItemStatus.fresh => MasteryStatus.fresh,
                },
                mixedWith: child.items[key]?.mixedWith,
              ),
          ],
        ),
        const SizedBox(height: MdSpace.s3),
        if (missed.isEmpty)
          Text(t.nothingMissed, style: md.text.body)
        else ...[
          Text(t.keepsMissing, style: md.text.caption),
          const SizedBox(height: MdSpace.s2),
          FilledButton.icon(
            onPressed: () async {
              final first = missed.first.$2;
              final navigator = Navigator.of(context);
              // The phone goes to the child: the gate's 5 minutes end now, and when
              // the level ends, by Continue or Stop, the child is back on the map,
              // never in the parent area (G-11).
              progress
                ..switchTo(child.id)
                ..closeParentGate();
              await navigator.push(
                MaterialPageRoute<void>(
                  builder: (_) => LevelScreen(
                    level: practicePlan(missed),
                    section: first.section,
                    content: content,
                    progress: progress,
                    audio: audio,
                    practice: true,
                  ),
                ),
              );
              navigator.popUntil((route) => route.isFirst);
            },
            icon: const Icon(MdIcons.refresh),
            label: Text(t.practiseTogether),
          ),
        ],
      ],
    );
  }
}
