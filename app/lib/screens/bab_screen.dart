// Inside a gate: the bab's lessons, in the book's order. A lesson that is not in the
// app yet says it is coming.
import 'package:material_ui/material_ui.dart';

import '../content/model.dart';
import '../design/components/green_banner.dart';
import '../design/icons.dart';
import '../design/locales.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import 'farm_card.dart';
import 'lesson_screen.dart';
import 'play.dart';

class BabScreen extends StatelessWidget {
  const BabScreen({super.key, required this.bab, required this.play});
  final Bab bab;
  final Play play;

  static Key lessonKey(int number) => Key('bab-lesson-$number');

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Scaffold(
      body: ListenableBuilder(
        listenable: play.progress,
        builder: (context, _) => Column(
          children: [
            GreenBanner(overline: bab.nameAr, titleAr: bab.titleAr, closeLabel: t.actionClose, onClose: () => Navigator.of(context).pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.all(MdSpace.s4),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(bottom: MdSpace.s3),
                        child: FarmCard(bab: bab, play: play),
                      ),
                    ),
                  ),
                  for (final l in bab.lessons)
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(bottom: MdSpace.s3),
                          child: _LessonCard(lesson: l, play: play),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  _LessonCard({required this.lesson, required this.play}) : super(key: BabScreen.lessonKey(lesson.number));
  final BabLesson lesson;
  final Play play;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final c = md.colors;
    final section = play.content.sectionById(lesson.sectionId);
    final total = section == null ? 0 : play.content.levelsFor(section.id).length;
    final done = section == null ? 0 : play.doneIn(section);
    final number = mdDigits(lesson.number, md.locale);
    void open() {
      if (section == null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(t.lessonSoonNote)));
      } else {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => LessonScreen(section: section, number: lesson.number, play: play, titleAudio: lesson.audio),
          ),
        );
      }
    }

    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: MdRadius.rLg, boxShadow: MdShadow.card(Theme.of(context).brightness)),
      child: Material(
        color: c.surfaceRaised,
        borderRadius: MdRadius.rLg,
        child: InkWell(
          borderRadius: MdRadius.rLg,
          onTap: open,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(MdSpace.s4),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: section == null ? null : MdGradient.softGreen,
                    color: section == null ? c.locked : null,
                  ),
                  child: section == null
                      ? Icon(MdIcons.lock, color: c.lockedInk)
                      : Text(number, style: md.text.title.copyWith(color: c.onBrand)),
                ),
                const SizedBox(width: MdSpace.s4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        section == null ? '${t.worldTitle(number)} · ${t.gateSoon}' : t.worldTitle(number),
                        style: md.text.caption.copyWith(color: section == null ? c.inkMuted : c.brand),
                      ),
                      Text(
                        lesson.titleAr,
                        textDirection: TextDirection.rtl,
                        style: md.text.heading.copyWith(fontFamily: MdFonts.cairo, color: section == null ? c.inkMuted : c.ink),
                      ),
                      if (section != null) ...[
                        const SizedBox(height: MdSpace.s2),
                        MdProgressBar(value: total == 0 ? 0 : done / total),
                        const SizedBox(height: MdSpace.s1),
                        Text(t.stickerCount(mdDigits(done, md.locale), mdDigits(total, md.locale)), style: md.text.caption),
                        if (play.familiesIn(section) case (final held, final all) when all > 0)
                          Row(
                            children: [
                              Icon(MdIcons.people, size: MdSize.iconSm, color: c.brand),
                              const SizedBox(width: MdSpace.s1),
                              Expanded(
                                child: Text(
                                  t.familyCount(mdDigits(held, md.locale), mdDigits(all, md.locale)),
                                  style: md.text.caption.copyWith(color: c.brand),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: MdSpace.s2),
                Icon(MdIcons.chevronForward, color: c.inkMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
