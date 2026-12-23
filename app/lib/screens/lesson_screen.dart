// A lesson: its letters laid out as on the book's page, right to left in every
// language. Each is a small stage of its own: listen, find, draw.
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../content/model.dart';
import '../design/components/green_banner.dart';
import '../design/components/letter_tile.dart';
import '../design/components/md_components.dart';
import '../design/components/round_buttons.dart';
import '../design/icons.dart';
import '../design/locales.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../lesson/levels.dart';
import 'page_screen.dart';
import 'play.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.section, required this.number, required this.play, this.titleAudio});
  final Section section;

  /// The lesson's place in its bab.
  final int number;

  /// The reciter saying the lesson's title, heard as it opens.
  final String? titleAudio;
  final Play play;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  final _currentKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.titleAudio case final title?) widget.play.audio.playClips([title]);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showCurrent());
  }

  @override
  void dispose() {
    widget.play.audio.stop();
    super.dispose();
  }

  /// The book's pages are ready before the child opens them.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final page in widget.section.pages) {
      if (page.image case final image?) precacheImage(AssetImage(image), context, onError: (_, _) {});
    }
  }

  void _showCurrent() {
    final ctx = _currentKey.currentContext;
    if (ctx == null || !mounted) return;
    Scrollable.ensureVisible(ctx, alignment: .5, duration: MdMotion.of(context, MdMotion.standard), curve: MdMotion.enter);
  }

  Future<void> _open(LevelPlan l) async {
    if (widget.play.stateOf(l) == LevelState.locked) return widget.play.audio.playPrompt('mapLocked');
    await widget.play.open(context, widget.section, l);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showCurrent());
  }

  /// The page's own rows; a letter's shapes fill a row; other content is two to a row.
  List<List<LevelPlan>> _rows() {
    final levels = widget.play.content.levelsFor(widget.section.id);
    if (levels.every((l) => l.letter != null && l.items.length > 1)) {
      return [
        for (final l in levels) [l],
      ];
    }
    return pageRows(levels) ?? [for (var i = 0; i < levels.length; i += 2) levels.sublist(i, min(i + 2, levels.length))];
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final play = widget.play;
    final locale = Localizations.localeOf(context);
    final groups = play.familyGroupsOf(widget.section);
    String digits(int n) => mdDigits(n, md.locale);
    String label(LevelPlan l) {
      final level = switch (play.stateOf(l)) {
        LevelState.done => t.levelDoneLabel(digits(l.number), digits(play.progress.starsFor(l.id) ?? 0), digits(3)),
        LevelState.locked => t.levelLockedLabel(digits(l.number)),
        LevelState.current || LevelState.open => t.levelLabel(digits(l.number)),
      };
      return switch (l.letter) {
        final letter? => '${letter.nameFor(locale)}. $level',
        null => level,
      };
    }

    return Scaffold(
      body: ListenableBuilder(
        listenable: play.progress,
        builder: (context, _) => Column(
          children: [
            GreenBanner(
              overline: t.worldTitle(digits(widget.number)),
              titleAr: widget.section.titleAr,
              closeLabel: t.actionClose,
              onClose: () => Navigator.of(context).pop(),
              trailing: MdRoundButton(
                icon: MdIcons.book,
                label: t.openBook,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PageScreen(section: widget.section, audio: play.audio),
                  ),
                ),
              ),
            ),
            if (widget.section.sample)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: MdSpace.s2),
                child: Text(t.sampleContent, style: md.text.caption.copyWith(color: md.colors.ink)),
              ),
            Expanded(
              // Every row is built, so the lesson can always scroll to the glowing letter.
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.all(MdSpace.s4),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
                    child: Column(
                      children: [
                        for (final row in _rows()) ...[
                          Padding(
                            padding: const EdgeInsetsDirectional.only(bottom: MdSpace.s3),
                            child: Row(
                              textDirection: TextDirection.rtl, // the page's own order
                              children: [
                                for (final (i, l) in row.indexed) ...[
                                  if (i > 0) const SizedBox(width: MdSpace.s3),
                                  Expanded(
                                    child: PulseOnce(
                                      active: play.stateOf(l) == LevelState.current,
                                      child: LetterTile(
                                        key: play.stateOf(l) == LevelState.current ? _currentKey : null,
                                        glyphs: [for (final item in l.items) item.text],
                                        spread: l.letter != null && l.items.length > 1,
                                        state: play.stateOf(l),
                                        stars: play.progress.starsFor(l.id) ?? 0,
                                        semanticsLabel: label(l),
                                        onTap: () => _open(l),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (groups.where((g) => row.contains(g.last)).firstOrNull case final group?)
                            _AfterRow(section: widget.section, row: group, play: play),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// After each row of the page: read it with the family, then go over it again. Both
/// open once the row's letters are done, and neither holds up the next letter.
class _AfterRow extends StatelessWidget {
  const _AfterRow({required this.section, required this.row, required this.play});
  final Section section;
  final List<LevelPlan> row;
  final Play play;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    if (!play.progress.settings.allOpen && !row.every((l) => play.progress.isDone(l.id))) return const SizedBox(height: MdSpace.s2);
    final done = play.familyDone(row);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: MdSpace.s5),
      child: Row(
        children: [
          Expanded(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(MdSize.tapKid)),
              onPressed: () => play.openFamily(context, section, row),
              icon: Icon(done ? MdIcons.checkCircle : MdIcons.people),
              label: Text(t.familySession, textAlign: TextAlign.center),
            ),
          ),
          const SizedBox(width: MdSpace.s3),
          Expanded(
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(MdSize.tapKid)),
              onPressed: () => play.review(context, section, row),
              icon: const Icon(MdIcons.refresh),
              label: Text(t.reviewRow, textAlign: TextAlign.center),
            ),
          ),
        ],
      ),
    );
  }
}
