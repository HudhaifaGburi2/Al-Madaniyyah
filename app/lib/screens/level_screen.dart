// One level: about 5 minutes of short steps, then the stars.
// Listen and Find it for each item, then Trace it (lib/lesson/steps.dart).
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/lesson_audio.dart';
import '../content/library.dart';
import '../content/model.dart';
import '../design/components/lesson_progress.dart';
import '../design/components/letter_card.dart';
import '../design/components/md_components.dart';
import '../design/components/trace_pad.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../lesson/levels.dart';
import '../lesson/scoring.dart';
import '../lesson/steps.dart';
import '../progress/progress_store.dart';

class LevelScreen extends StatefulWidget {
  const LevelScreen({
    super.key,
    required this.level,
    required this.section,
    required this.content,
    required this.progress,
    required this.audio,
    this.random,
    this.practice = false,
  });

  final LevelPlan level;
  final Section section;
  final ContentLibrary content;
  final ProgressStore progress;
  final LessonAudio audio;

  /// Shuffles the Find it choices. Tests pass a seeded one.
  final Random? random;

  /// Practise together from the parent area: answers count for review, but no
  /// stars are recorded for a level.
  final bool practice;

  @override
  State<LevelScreen> createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {
  late final List<LessonStep> _steps = buildSteps(widget.level, widget.section, widget.content.strokes, widget.random ?? Random());
  int _index = 0;
  int _firstTryRight = 0;
  bool _answered = false;
  int? _stars;

  void _solved({bool firstTry = false}) {
    if (_steps[_index].isChecked && firstTry) _firstTryRight++;
    widget.audio.playEffect(SoundEffect.right);
    setState(() => _answered = true);
  }

  void _next() {
    if (_index + 1 < _steps.length) {
      setState(() {
        _index++;
        _answered = false;
      });
      return;
    }
    final stars = starsFor(firstTryRight: _firstTryRight, checked: _steps.where((s) => s.isChecked).length);
    if (!widget.practice) widget.progress.recordLevel(widget.level.id, stars);
    widget.audio.playEffect(SoundEffect.stars);
    setState(() => _stars = stars);
  }

  Future<void> _confirmClose() async {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final stop = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: md.colors.surfaceRaised,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(MdRadius.xl))),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(MdSpace.s5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(t.stopLevelQuestion, style: md.text.heading, textAlign: TextAlign.center),
              const SizedBox(height: MdSpace.s5),
              ChunkyButton(label: t.actionKeepGoing, onPressed: () => Navigator.pop(context, false)),
              const SizedBox(height: MdSpace.s3),
              ChunkyButton(label: t.actionStop, tone: ChunkyTone.neutral, onPressed: () => Navigator.pop(context, true)),
            ],
          ),
        ),
      ),
    );
    if (stop == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final stars = _stars;
    if (stars != null) {
      return Scaffold(
        body: SafeArea(
          child: _LevelComplete(stars: stars, onContinue: () => Navigator.of(context).pop()),
        ),
      );
    }
    final step = _steps[_index];
    // Android back asks the same question as the close button; on iPhone the edge
    // swipe is switched off while a level is open. The stars screen above lets
    // back go freely.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmClose();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(MdSpace.s3, MdSpace.s2, MdSpace.s5, 0),
                child: LessonProgress(
                  done: _index + (_answered ? 1 : 0),
                  total: _steps.length,
                  closeLabel: t.actionClose,
                  onClose: _confirmClose,
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsetsDirectional.all(MdSpace.s5),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
                      child: KeyedSubtree(
                        key: ValueKey(_index),
                        child: switch (step) {
                          ListenStep() => _ListenView(step: step, audio: widget.audio, onContinue: _next),
                          FindStep() => _FindView(
                            step: step,
                            audio: widget.audio,
                            onSolved: (firstTry) => _solved(firstTry: firstTry),
                          ),
                          TraceStep() => _TraceView(step: step, onDone: _solved),
                        },
                      ),
                    ),
                  ),
                ),
              ),
              if (_answered)
                TweenAnimationBuilder<Offset>(
                  tween: Tween(begin: const Offset(0, 1), end: Offset.zero),
                  duration: MdMotion.of(context, MdMotion.standard),
                  curve: MdMotion.enter,
                  builder: (context, offset, child) => FractionalTranslation(translation: offset, child: child),
                  child: FeedbackBanner(kind: FeedbackKind.right, message: t.feedbackRight, actionLabel: t.actionContinue, onAction: _next),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListenView extends StatefulWidget {
  const _ListenView({required this.step, required this.audio, required this.onContinue});
  final ListenStep step;
  final LessonAudio audio;
  final VoidCallback onContinue;

  @override
  State<_ListenView> createState() => _ListenViewState();
}

class _ListenViewState extends State<_ListenView> {
  int _plays = 0;

  @override
  void initState() {
    super.initState();
    _play(); // the recording plays once on entry; no auto-advance
  }

  void _play() {
    widget.audio.playItem(widget.step.item);
    setState(() => _plays++);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final item = widget.step.item;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(t.stepListen, style: md.text.title, textAlign: TextAlign.center),
        const SizedBox(height: MdSpace.s5),
        LetterCard(
          glyph: item.text,
          semanticsLabel: item.nameFor(Localizations.localeOf(context)),
          size: item.kind == ItemKind.letter ? QaidaSize.xl : QaidaSize.lg,
          playLabel: t.actionListenAgain,
          playCount: _plays,
          onPlay: _play,
        ),
        const SizedBox(height: MdSpace.s6),
        ChunkyButton(label: t.actionContinue, icon: Icons.arrow_forward_rounded, onPressed: widget.onContinue),
      ],
    );
  }
}

class _FindView extends StatefulWidget {
  const _FindView({required this.step, required this.audio, required this.onSolved});
  final FindStep step;
  final LessonAudio audio;
  final ValueChanged<bool> onSolved;

  @override
  State<_FindView> createState() => _FindViewState();
}

class _FindViewState extends State<_FindView> {
  final Set<String> _missed = {};
  int _misses = 0;
  bool _solved = false;

  @override
  void initState() {
    super.initState();
    widget.audio.playItem(widget.step.item);
  }

  void _tap(Item choice) {
    if (_solved) return;
    if (choice.id == widget.step.item.id) {
      setState(() => _solved = true);
      widget.onSolved(_misses == 0);
      return;
    }
    // A wrong tap never ends the round: the tile turns try-again and the reciter plays again.
    setState(() {
      _missed.add(choice.id);
      _misses++;
    });
    widget.audio.playEffect(SoundEffect.tryAgain);
    widget.audio.playItem(widget.step.item);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final locale = Localizations.localeOf(context);
    final target = widget.step.item;
    ChoiceState stateOf(Item c) {
      if (_solved) return c.id == target.id ? ChoiceState.correct : ChoiceState.disabled;
      return _missed.contains(c.id) ? ChoiceState.tryAgain : ChoiceState.idle;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(t.stepFindIt, style: md.text.title, textAlign: TextAlign.center),
        const SizedBox(height: MdSpace.s4),
        PlayButton(label: t.actionListenAgain, onTap: () => widget.audio.playItem(target)),
        const SizedBox(height: MdSpace.s5),
        Wrap(
          // Same tile order in every language: the child matches shapes, not reading order.
          textDirection: TextDirection.ltr,
          alignment: WrapAlignment.center,
          spacing: MdSpace.s4,
          runSpacing: MdSpace.s4,
          children: [
            for (final c in widget.step.choices)
              _PulseOnce(
                // After 2 misses the right tile gently pulses.
                active: !_solved && _misses >= 2 && c.id == target.id,
                child: ChoiceTile(glyph: c.text, state: stateOf(c), semanticsLabel: c.nameFor(locale), onTap: () => _tap(c)),
              ),
          ],
        ),
      ],
    );
  }
}

class _TraceView extends StatelessWidget {
  const _TraceView({required this.step, required this.onDone});
  final TraceStep step;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(t.stepTraceIt, style: md.text.title, textAlign: TextAlign.center),
        const SizedBox(height: MdSpace.s5),
        TracePad(
          letter: step.strokes,
          semanticsLabel: t.traceLabel(step.item.nameFor(Localizations.localeOf(context))),
          onComplete: onDone,
        ),
      ],
    );
  }
}

class _LevelComplete extends StatelessWidget {
  const _LevelComplete({required this.stars, required this.onContinue});
  final int stars;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(MdSpace.s5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(t.levelDone, style: md.text.display, textAlign: TextAlign.center),
              const SizedBox(height: MdSpace.s5),
              StarRow(earned: stars, size: 56),
              const SizedBox(height: MdSpace.s7),
              ChunkyButton(label: t.actionContinue, icon: Icons.arrow_forward_rounded, onPressed: onContinue),
            ],
          ),
        ),
      ),
    );
  }
}

/// Scales its child up and back once when [active] turns true. Off under reduced motion.
class _PulseOnce extends StatefulWidget {
  const _PulseOnce({required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  State<_PulseOnce> createState() => _PulseOnceState();
}

class _PulseOnceState extends State<_PulseOnce> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: MdMotion.celebrate);
  late final Animation<double> _scale = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.08), weight: 1),
    TweenSequenceItem(tween: Tween(begin: 1.08, end: 1.0), weight: 1),
  ]).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));

  @override
  void didUpdateWidget(_PulseOnce old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active && !MdMotion.reduced(context)) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(scale: _scale, child: widget.child);
}
