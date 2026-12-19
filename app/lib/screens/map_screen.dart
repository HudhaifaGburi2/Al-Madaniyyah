// The child's home: the Qaida as a winding path that climbs from the bottom.
// Each section is a world; each level is a MapNode (design system: MapNode).
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/lesson_audio.dart';
import '../content/library.dart';
import '../content/model.dart';
import '../design/components/companion_plant.dart';
import '../design/components/map_node.dart';
import '../design/components/md_components.dart';
import '../design/components/streak_chip.dart';
import '../design/components/round_buttons.dart';
import '../design/locales.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../lesson/levels.dart';
import '../lesson/steps.dart';
import '../progress/progress_store.dart';
import '../progress/review.dart';
import '../progress/rewards.dart';
import 'level_screen.dart';
import 'page_screen.dart';
import 'parent_screen.dart';
import 'sticker_book_screen.dart';
import 'sticker_moment_screen.dart';
import 'week_sheet.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, required this.content, required this.progress, required this.audio});
  final ContentLibrary content;
  final ProgressStore progress;
  final LessonAudio audio;

  static const parentKey = Key('map-parent');
  static const palmKey = Key('map-palm');
  static const practiseKey = Key('map-practise');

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

  int? _lastStage;

  RewardFacts _facts() =>
      rewardFactsFor(widget.progress, widget.content, firstDayOfWeek: MaterialLocalizations.of(context).firstDayOfWeekIndex);

  bool get _restTime {
    final limit = widget.progress.settings.dailyLimitMinutes;
    return limit > 0 && widget.progress.playedToday >= Duration(minutes: limit);
  }

  /// The daily time limit is up: a calm stop, no countdown, and only a grown-up can change it.
  Future<void> _showRest() async {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    widget.audio.playPrompt('restBody');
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
    if (ask == true && mounted) await _openParent();
  }

  Future<void> _openParent() => openParentArea(context, progress: widget.progress, content: widget.content, audio: widget.audio);

  Widget _header(BuildContext context) {
    final t = L10n.of(context);
    final facts = _facts();
    final stage = facts.palmStage;
    final grew = _lastStage != null && stage > _lastStage!;
    _lastStage = stage;
    final practise = _practice().isNotEmpty;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(MdSpace.s4, MdSpace.s2, MdSpace.s3, 0),
      child: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth;
          return Row(
            children: [
              SizedBox(
                width: 64,
                height: 80,
                child: FittedBox(
                  child: CompanionPlant(
                    key: MapScreen.palmKey,
                    stage: stage,
                    justGrew: grew,
                    semanticsLabel: t.companionLabel,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => StickerBookScreen(facts: _facts()))),
                  ),
                ),
              ),
              const SizedBox(width: MdSpace.s3),
              // At large text with a long streak and Practise showing, the chip
              // shrinks to the room left rather than pushing the row off screen.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: max(0, width - 64 - MdSpace.s3 - (practise ? MdSize.tapKid + MdSpace.s2 : 0) - MdSize.tapParent),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: StreakChip(
                    days: facts.streak.count,
                    shieldAvailable: facts.streak.shieldReady,
                    practisedToday: facts.streak.practisedToday,
                    onTap: () => showWeekSheet(context, _facts().streak),
                  ),
                ),
              ),
              const Spacer(),
              // The child's own practice: there only when something is due today. Sky
              // with an ear, since practice is listen and find; the replay arrow means
              // try again (C-47).
              if (practise) ...[
                MdRoundButton(key: MapScreen.practiseKey, icon: Icons.hearing_rounded, label: t.practiseAlone, onTap: _practise),
                const SizedBox(width: MdSpace.s2),
              ],
              IconButton(
                key: MapScreen.parentKey,
                tooltip: t.parentAreaButton,
                constraints: const BoxConstraints(minWidth: MdSize.tapParent, minHeight: MdSize.tapParent),
                icon: Icon(Icons.lock_rounded, color: MdTheme.of(context).colors.inkMuted),
                onPressed: _openParent,
              ),
            ],
          );
        },
      ),
    );
  }

  /// What the tutor brings back today (smart review, P1-23): up to 3 due items,
  /// all from the world of the first, so the choices stay in one world.
  List<(String, PlacedItem)> _practice() {
    final found = [
      for (final key in dueItems(widget.progress.active.items, widget.progress.today))
        if (widget.content.itemByKey(key) case final p?) (key, p),
    ];
    if (found.isEmpty) return const [];
    final world = found.first.$2.section.id;
    return found.where((f) => f.$2.section.id == world).take(3).toList();
  }

  Future<void> _practise() async {
    final items = _practice();
    if (items.isNotEmpty) await _open(items.first.$2.section, practicePlan(items), practice: true);
  }

  Future<void> _open(Section section, LevelPlan level, {bool practice = false}) async {
    if (_restTime) return _showRest();
    final before = earnedStickers(_facts());
    final route = MaterialPageRoute<void>(
      builder: (_) => LevelScreen(
        level: level,
        section: section,
        content: widget.content,
        progress: widget.progress,
        audio: widget.audio,
        practice: practice,
      ),
    );
    await Navigator.of(context).push(route);
    // The level stops its sound as it is taken down; wait until it is gone, so
    // that stop cannot cut the sticker's chime.
    await route.completed;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    // A sticker earned in this level gets its moment, once; never more than one
    // per level (BadgeSticker README). Any others are already in the book.
    final after = earnedStickers(_facts());
    final fresh = [
      for (final s in Sticker.values)
        if (after.contains(s) && !before.contains(s)) s,
    ];
    if (fresh.isNotEmpty) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => StickerMomentScreen(sticker: fresh.first, audio: widget.audio),
        ),
      );
      if (!mounted) return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToCurrent());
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
            // glowing level wherever it is (a few hundred nodes at most). The map
            // climbs upward from level 1, so each world's band comes first and
            // stays pinned at the bottom edge while its levels scroll.
            final map = CustomScrollView(
              reverse: true,
              slivers: [
                for (final (i, section) in widget.content.sections.indexed)
                  SliverMainAxisGroup(
                    slivers: [
                      PinnedHeaderSliver(
                        child: _WorldBand(
                          number: i + 1,
                          section: section,
                          onOpenBook: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => PageScreen(section: section, audio: widget.audio),
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s5, vertical: MdSpace.s3),
                          child: Center(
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
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: MdSpace.s5)),
              ],
            );
            return Column(
              children: [
                _header(context),
                Expanded(child: map),
              ],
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
  });

  final int number;
  final Section section;
  final List<LevelPlan> levels;
  final MapNodeState Function(LevelPlan) stateOf;
  final int Function(LevelPlan) starsOf;
  final GlobalKey currentKey;
  final ValueChanged<LevelPlan> onTap;

  /// Zig-zag across the column. The path does not mirror in RTL; only labels do.
  static const _zigzag = [0.0, 0.6, 0.0, -0.6];
  static const _rowHeight = MdSize.mapNode + 24 + MdSpace.s7;

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    final c = md.colors;
    final t = L10n.of(context);
    String digits(int n) => mdDigits(n, md.locale);
    // Rows top to bottom: the last level first, so level 1 sits at the bottom.
    final rows = levels.reversed.toList();
    double xOf(LevelPlan l) => _zigzag[(l.number - 1) % _zigzag.length];

    return SizedBox(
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
                    child: PulseOnce(
                      // The glowing node pulses once when the map opens (MapNode README).
                      active: stateOf(l) == MapNodeState.current,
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
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A world's band: its number, the Arabic lesson name and the book button. It
/// stays pinned at the bottom of the map while that world's levels scroll, so a
/// child always sees where they are (tracker P0-20 item 10).
class _WorldBand extends StatelessWidget {
  const _WorldBand({required this.number, required this.section, required this.onOpenBook});

  final int number;
  final Section section;
  final VoidCallback onOpenBook;

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    final c = md.colors;
    final t = L10n.of(context);
    final tints = [c.brandSoft, c.skySoft, c.goldSoft, c.coralSoft];
    String digits(int n) => mdDigits(n, md.locale);
    // A backdrop in the page colour, so levels scrolling under the pinned band
    // never show through its sides.
    return ColoredBox(
      color: c.surface,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(MdSpace.s5, MdSpace.s3, MdSpace.s5, MdSpace.s3),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
            child: Container(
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
          ),
        ),
      ),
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
