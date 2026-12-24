// The child's home: the field, a gentle hill with one gate for each of the book's 13
// babs, climbed from the bottom. A gate opens on its bab's lessons (bab_screen.dart);
// the button at the bottom goes straight to the next letter.
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/lesson_audio.dart';
import '../content/library.dart';
import '../content/model.dart';
import '../design/components/companion_plant.dart';
import '../design/components/green_banner.dart';
import '../design/components/md_components.dart';
import '../design/components/round_buttons.dart';
import '../design/components/streak_chip.dart';
import '../design/grove/breeze.dart';
import '../design/grove/gate.dart';
import '../design/grove/hill.dart';
import '../design/grove/open_land.dart';
import '../design/grove/palm.dart';
import '../design/icons.dart';
import '../design/locales.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../progress/progress_store.dart';
import '../tutor/tutor_lines.dart';
import 'bab_screen.dart';
import 'family_card.dart';
import 'farm_card.dart';
import 'play.dart';
import 'sticker_book_screen.dart';
import 'week_sheet.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, required this.content, required this.progress, required this.audio, this.tutorLines});
  final ContentLibrary content;
  final ProgressStore progress;
  final LessonAudio audio;
  final TutorLines? tutorLines;

  static const parentKey = Key('map-parent');
  static const palmKey = Key('map-palm');
  static const practiseKey = Key('map-practise');
  static const habitsKey = Key('map-habits');
  static const familyKey = Key('map-family');
  static const farmKey = Key('map-farm');
  static const landKey = Key('map-land');
  static const continueKey = Key('map-continue');
  static Key gateKey(int bab) => Key('map-gate-$bab');

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final Play _play = Play(content: widget.content, progress: widget.progress, audio: widget.audio, tutorLines: widget.tutorLines);

  static const _gate = Size(124, 132);
  static const _gateTop = 10.0;

  /// Built with the first layout, so the hill opens with the current gate in view.
  ScrollController? _scroll;

  int? _lastStage;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  Widget _header(BuildContext context) {
    final t = L10n.of(context);
    final facts = _play.facts(context);
    final stage = facts.palmStage;
    final grew = _lastStage != null && stage > _lastStage!;
    _lastStage = stage;
    final practise = _play.practice().isNotEmpty;
    final fruitWaits = widget.progress.waitingGifts.isNotEmpty;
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
                    onTap: () =>
                        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => StickerBookScreen(facts: _play.facts(context)))),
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
                    onTap: () => showWeekSheet(context, _play.facts(context).streak),
                  ),
                ),
              ),
              const Spacer(),
              // The child's own practice: there only when something is due today. Sky
              // with an ear, since practice is listen and find; the replay arrow means
              // try again (C-47).
              if (practise) ...[
                MdRoundButton(key: MapScreen.practiseKey, icon: MdIcons.ear, label: t.practiseAlone, onTap: () => _play.practise(context)),
                const SizedBox(width: MdSpace.s2),
              ],
              IconButton(
                key: MapScreen.parentKey,
                // A gold dot while a fruit waits for the parents.
                tooltip: fruitWaits ? '${t.parentAreaButton}: ${t.fruitWaits}' : t.parentAreaButton,
                constraints: const BoxConstraints(minWidth: MdSize.tapParent, minHeight: MdSize.tapParent),
                icon: Badge(
                  isLabelVisible: fruitWaits,
                  smallSize: 12,
                  backgroundColor: MdTheme.of(context).colors.gold,
                  child: Icon(MdIcons.lock, color: MdTheme.of(context).colors.inkMuted),
                ),
                onPressed: () => _play.openParent(context),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _hill(BuildContext context) {
    final babs = widget.content.babs;
    final currentSection = _play.current?.$1.id;
    final currentBab = max(0, babs.indexWhere((b) => b.lessons.any((l) => l.sectionId != null && l.sectionId == currentSection)));
    final rowHeight = _gateTop + _gate.height + MediaQuery.textScalerOf(context).scale(96) + MdSpace.s5;
    return LayoutBuilder(
      builder: (context, box) {
        final shape = HillShape(
          gates: babs.length,
          rowHeight: rowHeight,
          topHeight: max(box.maxHeight - rowHeight * babs.length, 320),
          gateFoot: _gateTop + _gate.height,
          width: box.maxWidth,
        );
        final lastOffset = max(0.0, shape.height - box.maxHeight);
        _scroll ??= ScrollController(initialScrollOffset: (currentBab * rowHeight - (box.maxHeight - rowHeight) / 2).clamp(0, lastOffset));
        return Breeze(
          child: ListView.builder(
            controller: _scroll,
            reverse: true, // the first bab is at the foot of the hill
            itemCount: babs.length + 1,
            itemBuilder: (context, i) {
              final last = i == babs.length;
              return SizedBox(
                height: last ? shape.topHeight : rowHeight,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: HillPainter(shape: shape, top: last ? 0 : shape.rowTop(i), gateWidth: _gate.width),
                        ),
                      ),
                    ),
                    if (last) ..._land(context, shape) else ..._row(context, babs[i], shape, i, current: i == currentBab),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  /// Behind the last gate: the open land with every palm the child has planted, in all
  /// the babs together. A tap opens the farm, where each palm carries its letter.
  List<Widget> _land(BuildContext context, HillShape shape) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final farms = [for (final b in widget.content.babs) _play.palmsOf(b)];
    final planted = farms.fold(0, (n, f) => n + f.$1), room = farms.fold(0, (n, f) => n + f.$2);
    final farm = _play.farmNow;
    final words = planted == 0 ? t.farmEmpty : t.farmCount(mdDigits(planted, md.locale), mdDigits(room, md.locale));
    return [
      Positioned.fill(
        child: Semantics(
          button: farm != null,
          label: words,
          excludeSemantics: true,
          child: GestureDetector(
            key: MapScreen.landKey,
            behavior: HitTestBehavior.opaque,
            onTap: farm == null ? null : () => _play.openFarm(context, farm),
            child: Stack(
              children: [
                Positioned.fill(
                  child: OpenLand(palms: planted, horizon: shape.horizon),
                ),
                Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    margin: const EdgeInsetsDirectional.all(MdSpace.s3),
                    padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s4, vertical: MdSpace.s2),
                    decoration: BoxDecoration(
                      color: md.colors.surfaceRaised,
                      borderRadius: MdRadius.rLg,
                      boxShadow: MdShadow.card(Theme.of(context).brightness),
                    ),
                    child: Text(words, style: md.text.label, textAlign: TextAlign.center),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ];
  }

  List<Widget> _row(BuildContext context, Bab bab, HillShape shape, int i, {required bool current}) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final c = md.colors;
    final side = shape.alignment(i);
    final sections = [for (final l in bab.lessons) ?widget.content.sectionById(l.sectionId)];
    final total = sections.fold(0, (n, s) => n + widget.content.levelsFor(s.id).length);
    final done = sections.fold(0, (n, s) => n + _play.doneIn(s));
    final far = i / shape.gates;
    return [
      // Palms on the sides the gate leaves free. None at the last gate: the palms seen
      // from there are the child's own, and a child may count them.
      for (final (x, h, phase) in [
        if (i < shape.gates - 1) ...[
          (side > .1 ? -.92 : .92, 150.0 - 40 * far, i * .29),
          (side > .1 ? -.5 : (side < -.1 ? .5 : -.92), 116.0 - 30 * far, i * .53 + .4),
        ],
      ])
        Align(
          alignment: Alignment(x * (1 - .25 * far), -.35),
          child: ExcludeSemantics(
            child: SwayingPalm(height: h, phase: phase % 1, lean: -x.sign * .4),
          ),
        ),
      Align(
        alignment: Alignment(side, -1),
        child: Semantics(
          button: true,
          label: bab.ready ? '${bab.nameAr}: ${bab.titleAr}' : '${bab.nameAr}: ${bab.titleAr}. ${t.gateSoon}',
          excludeSemantics: true,
          child: FocusableActionDetector(
            actions: {
              ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _openBab(bab)),
              ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: (_) => _openBab(bab)),
            },
            child: GestureDetector(
              key: MapScreen.gateKey(bab.number),
              behavior: HitTestBehavior.opaque,
              onTap: () => _openBab(bab),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: _gateTop),
                  PulseOnce(
                    active: current && bab.ready, // once, when the hill opens
                    child: GatePicture(size: _gate, ready: bab.ready, open: bab.ready ? .7 : 0),
                  ),
                  const SizedBox(height: MdSpace.s1),
                  Container(
                    width: 204,
                    padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s3, vertical: MdSpace.s2),
                    decoration: BoxDecoration(
                      color: c.surfaceRaised,
                      borderRadius: MdRadius.rLg,
                      boxShadow: MdShadow.card(Theme.of(context).brightness),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          bab.ready ? bab.nameAr : '${bab.nameAr} · ${t.gateSoon}',
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: md.text.caption.copyWith(color: bab.ready ? c.brand : c.inkMuted),
                        ),
                        Text(
                          bab.titleAr,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: md.text.label.copyWith(fontFamily: MdFonts.cairo, fontSize: md.text.caption.fontSize),
                        ),
                        if (bab.ready) ...[const SizedBox(height: MdSpace.s1), MdProgressBar(value: total == 0 ? 0 : done / total)],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ];
  }

  void _openBab(Bab bab) {
    if (!bab.ready) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(L10n.of(context).gateSoonNote)));
      return;
    }
    if (bab.audio case final title?) widget.audio.playClips([title]);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BabScreen(bab: bab, play: _play),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    // On a narrow phone the word "next" needs the room in languages where it is long.
    final narrow = MediaQuery.sizeOf(context).width < 380;
    final gap = narrow ? MdSpace.s2 : MdSpace.s3;
    return Scaffold(
      backgroundColor: MdGrove.sky,
      body: ListenableBuilder(
        listenable: widget.progress,
        builder: (context, _) {
          final next = _play.current;
          final farm = _play.farmNow;
          final family = _play.familyNow;
          return SafeArea(
            bottom: false,
            child: Column(
              children: [
                _header(context),
                Expanded(child: _hill(context)),
                if (next != null || farm != null)
                  DecoratedBox(
                    decoration: BoxDecoration(color: md.colors.surfaceRaised, boxShadow: MdShadow.large),
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: EdgeInsetsDirectional.symmetric(horizontal: narrow ? MdSpace.s3 : MdSpace.s5, vertical: MdSpace.s3),
                        child: Center(
                          heightFactor: 1,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (family case (:final section, :final level, :final open)) ...[
                                  FamilyCard(
                                    key: MapScreen.familyKey,
                                    play: _play,
                                    level: level,
                                    locked: !open,
                                    onTap: () => open ? _play.openFamily(context, section, level) : widget.audio.playPrompt('mapLocked'),
                                  ),
                                  const SizedBox(height: MdSpace.s3),
                                ],
                                Row(
                                  children: [
                                    if (next case (final section, final level))
                                      Expanded(
                                        child: ChunkyButton(
                                          key: MapScreen.continueKey,
                                          label: level.letter != null
                                              ? t.nextLetter(level.letter!.nameFor(Localizations.localeOf(context)))
                                              : t.nextLetter(t.levelLabel(mdDigits(level.number, md.locale))),
                                          icon: MdIcons.play,
                                          onPressed: () => _play.open(context, section, level),
                                        ),
                                      ),
                                    if (next != null && farm != null) SizedBox(width: gap),
                                    if (farm != null && next != null)
                                      FarmButton(key: MapScreen.farmKey, onTap: () => _play.openFarm(context, farm))
                                    else if (farm != null)
                                      Expanded(
                                        child: ChunkyButton(
                                          key: MapScreen.farmKey,
                                          label: t.farmTitle,
                                          icon: MdIcons.leaf,
                                          onPressed: () => _play.openFarm(context, farm),
                                        ),
                                      ),
                                    SizedBox(width: gap),
                                    HabitsButton(key: MapScreen.habitsKey, onTap: () => _play.openHabits(context)),
                                  ],
                                ),
                              ],
                            ),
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
    );
  }
}
