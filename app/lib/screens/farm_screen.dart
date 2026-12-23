// The farm of achievement (Hg, 2026-12-23): each bab of the book is a farm, and each
// letter the child finishes is a palm in it. The farms turn like the pages of the book.
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../content/model.dart';
import '../design/components/green_banner.dart';
import '../design/grove/farm.dart';
import '../design/locales.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../lesson/levels.dart';
import 'play.dart';

class FarmScreen extends StatefulWidget {
  const FarmScreen({super.key, required this.play, required this.bab});
  final Play play;

  /// The farm shown first.
  final Bab bab;

  static Key spotKey(String levelId) => Key('farm-$levelId');

  @override
  State<FarmScreen> createState() => _FarmScreenState();
}

class _FarmScreenState extends State<FarmScreen> {
  late final List<Bab> _babs = widget.play.content.babs;
  late int _index = max(0, _babs.indexOf(widget.bab));
  late final PageController _pages = PageController(initialPage: _index);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final bab = _babs[_index];
    final (done, total) = widget.play.palmsOf(bab);
    return Scaffold(
      backgroundColor: MdGrove.ground,
      body: Column(
        children: [
          GreenBanner(
            overline: '${t.farmTitle} · ${bab.nameAr}',
            titleAr: bab.titleAr,
            closeLabel: t.actionClose,
            onClose: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Directionality(
              textDirection: TextDirection.rtl, // farms follow the book's order
              child: PageView.builder(
                controller: _pages,
                itemCount: _babs.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => _Farm(play: widget.play, bab: _babs[i]),
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(color: md.colors.surfaceRaised, boxShadow: MdShadow.large),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsetsDirectional.all(MdSpace.s4),
                child: Center(
                  heightFactor: 1,
                  child: Text(
                    !bab.ready
                        ? t.gateSoonNote
                        : done == 0
                        ? t.farmEmpty
                        : t.farmCount(mdDigits(done, md.locale), mdDigits(total, md.locale)),
                    style: md.text.heading,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Farm extends StatelessWidget {
  const _Farm({required this.play, required this.bab});
  final Play play;
  final Bab bab;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final locale = Localizations.localeOf(context);
    final lessons = [
      for (final l in bab.lessons)
        if (play.content.sectionById(l.sectionId) case final s?) (l, play.content.levelsFor(s.id)),
    ];
    Widget sign(BabLesson l) => Padding(
      padding: const EdgeInsetsDirectional.only(top: MdSpace.s5, bottom: MdSpace.s3),
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s4, vertical: MdSpace.s1),
        decoration: BoxDecoration(
          color: MdGrove.signGreen,
          borderRadius: MdRadius.rMd,
          border: Border.all(color: MdGrove.wood, width: 3),
        ),
        child: Text(
          l.titleAr,
          textAlign: TextAlign.center,
          style: md.text.label.copyWith(fontFamily: MdFonts.cairo, color: MdGrove.path),
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final width = min(box.maxWidth, MdSize.contentMaxWidth) - 2 * MdSpace.s4;
        final columns = max(4, width ~/ 92);
        final spot = width / columns;
        Widget row(List<LevelPlan> levels, int first) => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final (i, l) in levels.indexed)
              if (play.progress.isDone(l.id) case final planted)
                FarmSpot(
                  key: FarmScreen.spotKey(l.id),
                  width: spot,
                  glyph: l.items.first.text,
                  planted: planted,
                  family: planted && play.familyMet(l),
                  semanticsLabel: planted
                      ? t.farmPalm((l.letter ?? l.items.first).nameFor(locale))
                      : t.farmPlace((l.letter ?? l.items.first).nameFor(locale)),
                  phase: ((first + i) * .37) % 1,
                  sways: (first + i) % 4 == 0,
                ),
          ],
        );
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: FarmField(
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(MdSpace.s4, 72, MdSpace.s4, MdSpace.s7),
                child: Column(
                  children: [
                    if (lessons.isEmpty)
                      for (var r = 0; r < 4; r++)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < columns; i++) FarmSpot(width: spot, glyph: ' ', planted: false, semanticsLabel: t.gateSoon),
                          ],
                        ),
                    for (final (lesson, levels) in lessons) ...[
                      sign(lesson),
                      for (var i = 0; i < levels.length; i += columns)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(bottom: MdSpace.s4),
                          child: row(levels.sublist(i, min(i + columns, levels.length)), i),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
