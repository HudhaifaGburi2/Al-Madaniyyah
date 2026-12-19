// The child's home: the Qaida as a winding path that climbs from the bottom.
// Each section is a world; each level is a MapNode (design system: MapNode).
import 'package:material_ui/material_ui.dart';

import '../audio/lesson_audio.dart';
import '../content/library.dart';
import '../content/model.dart';
import '../design/components/map_node.dart';
import '../design/components/round_buttons.dart';
import '../design/locales.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../lesson/levels.dart';
import '../progress/progress_store.dart';
import 'level_screen.dart';
import 'page_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, required this.content, required this.progress, required this.audio});
  final ContentLibrary content;
  final ProgressStore progress;
  final LessonAudio audio;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _currentKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToCurrent());
  }

  void _scrollToCurrent() {
    final ctx = _currentKey.currentContext;
    if (ctx == null || !mounted) return;
    Scrollable.ensureVisible(ctx, alignment: .5, duration: MdMotion.of(context, MdMotion.standard), curve: MdMotion.enter);
  }

  Future<void> _open(Section section, LevelPlan level) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            LevelScreen(level: level, section: section, content: widget.content, progress: widget.progress, audio: widget.audio),
      ),
    );
    if (mounted) WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToCurrent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.progress,
          builder: (context, _) {
            // One path through the whole book: done levels, then the glowing one, then locked.
            String? currentId;
            for (final s in widget.content.sections) {
              for (final l in widget.content.levelsFor(s.id)) {
                if (currentId == null && !widget.progress.isDone(l.id)) currentId = l.id;
              }
            }
            MapNodeState stateOf(LevelPlan l) => widget.progress.isDone(l.id)
                ? MapNodeState.done
                : l.id == currentId
                ? MapNodeState.current
                : MapNodeState.locked;

            // Every world is built, not lazily, so the map can always scroll to the
            // glowing level wherever it is (a few hundred nodes at most).
            return SingleChildScrollView(
              reverse: true, // the child climbs from the first level at the bottom
              padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s5, vertical: MdSpace.s5),
              child: Column(
                verticalDirection: VerticalDirection.up,
                children: [
                  for (final (i, section) in widget.content.sections.indexed)
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
                        child: _World(
                          number: i + 1,
                          section: section,
                          levels: widget.content.levelsFor(section.id),
                          stateOf: stateOf,
                          starsOf: (l) => widget.progress.starsFor(l.id) ?? 0,
                          currentKey: _currentKey,
                          onTap: (l) => stateOf(l) == MapNodeState.locked ? widget.audio.playPrompt('mapLocked') : _open(section, l),
                          onOpenBook: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => PageScreen(section: section, audio: widget.audio),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _World extends StatelessWidget {
  const _World({
    required this.number,
    required this.section,
    required this.levels,
    required this.stateOf,
    required this.starsOf,
    required this.currentKey,
    required this.onTap,
    required this.onOpenBook,
  });

  final int number;
  final Section section;
  final List<LevelPlan> levels;
  final MapNodeState Function(LevelPlan) stateOf;
  final int Function(LevelPlan) starsOf;
  final GlobalKey currentKey;
  final ValueChanged<LevelPlan> onTap;
  final VoidCallback onOpenBook;

  /// Zig-zag across the column. The path does not mirror in RTL; only labels do.
  static const _zigzag = [0.0, 0.6, 0.0, -0.6];
  static const _rowHeight = MdSize.mapNode + 24 + MdSpace.s7;

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    final c = md.colors;
    final t = L10n.of(context);
    final tints = [c.brandSoft, c.skySoft, c.goldSoft, c.coralSoft];
    String digits(int n) => mdDigits(n, md.locale);
    // Rows top to bottom: the last level first, so level 1 sits at the bottom.
    final rows = levels.reversed.toList();
    double xOf(LevelPlan l) => _zigzag[(l.number - 1) % _zigzag.length];

    return Column(
      children: [
        SizedBox(
          height: rows.length * _rowHeight,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _PathPainter(
                    xs: [for (final l in rows) xOf(l)],
                    done: [for (final l in rows) stateOf(l) == MapNodeState.done],
                    rowHeight: _rowHeight,
                    track: c.surfaceSunken,
                    doneTrack: c.brandSoft,
                  ),
                ),
              ),
              Column(
                children: [
                  for (final l in rows)
                    SizedBox(
                      height: _rowHeight,
                      child: Align(
                        alignment: Alignment(xOf(l), -1),
                        child: MapNode(
                          key: stateOf(l) == MapNodeState.current ? currentKey : null,
                          index: l.number,
                          state: stateOf(l),
                          stars: starsOf(l),
                          semanticsLabel: switch (stateOf(l)) {
                            MapNodeState.done => t.levelDoneLabel(digits(l.number), digits(starsOf(l)), digits(3)),
                            MapNodeState.locked => t.levelLockedLabel(digits(l.number)),
                            _ => t.levelLabel(digits(l.number)),
                          },
                          onTap: () => onTap(l),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsetsDirectional.all(MdSpace.s4),
          decoration: BoxDecoration(color: tints[(number - 1) % tints.length], borderRadius: MdRadius.rMd),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: MdSpace.s2,
                  runSpacing: MdSpace.s1,
                  children: [
                    Text(t.worldTitle(digits(number)), style: md.text.heading),
                    Text('·', style: md.text.heading),
                    // The Arabic lesson name is shown in every UI language, as its own RTL run.
                    Text(
                      section.titleAr,
                      textDirection: TextDirection.rtl,
                      style: md.text.heading.copyWith(
                        fontFamily: MdFonts.arabic,
                        height: md.text.heading.height! * (md.locale.isRtl ? 1 : 1.25),
                      ),
                    ),
                    if (section.sample) Text(t.sampleContent, style: md.text.caption.copyWith(color: c.ink)),
                  ],
                ),
              ),
              const SizedBox(width: MdSpace.s3),
              MdRoundButton(icon: Icons.menu_book_rounded, label: t.openBook, onTap: onOpenBook),
            ],
          ),
        ),
        const SizedBox(height: MdSpace.s6),
      ],
    );
  }
}

/// The winding 12px track behind the nodes. Done stretches are brand-soft.
class _PathPainter extends CustomPainter {
  _PathPainter({required this.xs, required this.done, required this.rowHeight, required this.track, required this.doneTrack});

  final List<double> xs; // per row, top to bottom
  final List<bool> done;
  final double rowHeight;
  final Color track, doneTrack;

  @override
  void paint(Canvas canvas, Size size) {
    const node = MdSize.mapNode;
    Offset centre(int row) => Offset((xs[row] + 1) / 2 * (size.width - node) + node / 2, row * rowHeight + node / 2);
    final paint = Paint()
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (var r = 0; r + 1 < xs.length; r++) {
      // The stretch from the lower (earlier) level up to the next one.
      paint.color = done[r + 1] ? doneTrack : track;
      canvas.drawLine(centre(r + 1), centre(r), paint);
    }
  }

  @override
  bool shouldRepaint(_PathPainter old) =>
      old.xs.length != xs.length || !_same(old.done, done) || old.track != track || old.doneTrack != doneTrack;

  static bool _same(List<bool> a, List<bool> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
