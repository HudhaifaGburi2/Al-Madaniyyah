// One level: about 5 minutes of short steps, then the stars.
// Listen and Find it for each item, then Trace it (lib/lesson/steps.dart).
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/lesson_audio.dart';
import '../audio/sound_queue.dart';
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
import '../progress/review.dart';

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

class _LevelScreenState extends State<LevelScreen> with WidgetsBindingObserver {
  /// The most one level adds to the daily time, for a phone left on the table.
  static const maxLevelTime = Duration(minutes: 15);

  /// Shuffles this level's choices. Saved with a part-done level so it resumes
  /// with the same steps; tests pass their own seeded Random.
  late final int _seed;
  late final Random _random;
  late final SoundQueue _sound = SoundQueue(widget.audio);
  late final List<LessonStep> _steps = buildSteps(widget.level, widget.section, widget.content.strokes, _random, mixedWith: _mixedWith);

  /// By item key, what the child last picked instead of it (P1-22).
  Map<String, String> get _mixedWith => {for (final MapEntry(:key, :value) in widget.progress.active.items.entries) key: ?value.mixedWith};
  late final int _fixedCount = _steps.length;
  // Time in this level for the daily limit, counted only while the app is in
  // front (tracker C-29): [_since] is null while the phone sleeps.
  Duration _played = Duration.zero;
  DateTime? _since;

  /// Items due from earlier days and items the child already knows, chosen when
  /// the level opens so the number of steps is known from the start.
  late final List<PlacedItem> _due, _known;
  late final int _reviewTotal;
  final List<Item> _missedHere = [];
  int _index = 0;
  int _firstTryRight = 0;
  bool _answered = false;
  bool _timeRecorded = false;
  int? _stars;

  /// Set once the level is saved as done (see [_finish]).
  int? _finalStars;

  int get _total => _fixedCount + _reviewTotal;

  @override
  void initState() {
    super.initState();
    _since = widget.progress.now;
    WidgetsBinding.instance.addObserver(this);
    final level = widget.level;
    final items = widget.progress.active.items;
    final here = {for (final i in level.items) level.keyFor(i)};
    PlacedItem? place(String key) => widget.content.itemByKey(key);
    final resume = widget.practice ? null : widget.progress.resumeFor(level.id);
    _seed = resume?.seed ?? Random().nextInt(1 << 31);
    _random = resume == null && widget.random != null ? widget.random! : Random(_seed);
    if (resume != null) {
      _due = [for (final k in resume.due) ?place(k)];
      _known = [for (final k in resume.known) ?place(k)];
    } else {
      // Practice is already a review: nothing due from elsewhere is added, but
      // letters the child knows still mix in, so one missed letter is not asked
      // four times.
      _due = widget.practice
          ? const []
          : [
              for (final k in dueItems(items, widget.progress.today))
                if (!here.contains(k)) ?place(k),
            ].take(2).toList();
      final dueKeys = {for (final p in _due) itemKey(p.section.id, p.page.id, p.item)};
      // Met before, most recent first, this world first.
      final seen = items.keys.where((k) => !here.contains(k) && !dueKeys.contains(k)).toList()
        ..sort((a, b) {
          final sameA = a.startsWith('${level.sectionId}/') ? 0 : 1, sameB = b.startsWith('${level.sectionId}/') ? 0 : 1;
          if (sameA != sameB) return sameA - sameB;
          return (items[b]!.lastSeen ?? '').compareTo(items[a]!.lastSeen ?? '');
        });
      _known = [for (final k in seen) ?place(k)].take(max(0, minCheckedSteps - level.items.length)).toList();
    }
    _reviewTotal = reviewCount(level, extra: _due.length);
    if (resume != null && resume.index > 0 && resume.index < _total) {
      _missedHere.addAll([for (final id in resume.missed) ?level.items.where((i) => i.id == id).firstOrNull]);
      _firstTryRight = resume.firstTryRight;
      if (resume.index >= _fixedCount) _planReview();
      _index = resume.index;
    }
    _sound.play(_introFor(_steps[_index], startsReview: _index == _fixedCount));
  }

  void _planReview() => _steps.addAll(
    buildReview(
      level: widget.level,
      section: widget.section,
      missedHere: _missedHere,
      due: _due,
      known: _known,
      mixedWith: _mixedWith,
      count: _reviewTotal,
      random: _random,
    ),
  );

  /// Keeps where the child is, so the level resumes here within a day.
  void _saveResume({bool notify = true}) {
    if (widget.practice || _finalStars != null) return;
    final index = _index + (_answered ? 1 : 0);
    if (index == 0 || index >= _total) return;
    widget.progress.saveResume(
      widget.level.id,
      LevelResume(
        seed: _seed,
        index: index,
        firstTryRight: _firstTryRight,
        missed: [for (final i in _missedHere) i.id],
        due: [for (final p in _due) itemKey(p.section.id, p.page.id, p.item)],
        known: [for (final p in _known) itemKey(p.section.id, p.page.id, p.item)],
      ),
      notify: notify,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Leaving by Stop has saved already; any other way out saves here, quietly,
    // since nothing may be rebuilt while the screen is taken down.
    _saveResume(notify: false);
    _recordTime(notify: false);
    _sound.stop();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _since ??= widget.progress.now;
    } else {
      _pauseClock();
      _sound.stop();
      _saveResume(); // the phone may close the app while it is in the background
    }
  }

  void _pauseClock() {
    final since = _since;
    if (since == null) return;
    _played += widget.progress.now.difference(since);
    _since = null;
  }

  /// What the child hears when a step opens: its instruction, then the reciter.
  /// The first review question is announced first.
  List<Sound> _introFor(LessonStep step, {bool startsReview = false}) => [
    if (startsReview) Sound.prompt('reviewTime'),
    ...switch (step) {
      ListenStep() => [Sound.prompt('stepListen'), Sound.item(step.item)],
      FindStep() => [Sound.prompt('stepFindIt'), Sound.item(step.item)],
      TraceStep() => [Sound.prompt('stepTraceIt')],
    },
  ];

  void _recordTime({bool notify = true}) {
    if (_timeRecorded) return;
    _timeRecorded = true;
    _pauseClock();
    widget.progress.addPlayTime(_played > maxLevelTime ? maxLevelTime : _played, notify: notify);
  }

  /// A Find it answered right: [firstTry] counts for stars; [mixedWith] is the
  /// Arabic text tapped first by mistake, if any.
  Future<void> _found(FindStep step, {required bool firstTry, String? mixedWith}) async {
    if (firstTry) _firstTryRight++;
    // Misses before the review round shape it; later ones are saved as answers only.
    if (!firstTry && _index < _fixedCount && !_missedHere.contains(step.item)) _missedHere.add(step.item);
    widget.progress.recordAnswer(step.key, firstTry: firstTry, mixedWith: mixedWith);
    await _celebrate();
  }

  Future<void> _traced(TraceStep step) async {
    widget.progress.recordTrace(step.key);
    await _celebrate();
  }

  Future<void> _celebrate() async {
    setState(() => _answered = true);
    if (_index + 1 >= _total) _finish(); // the last answer finishes the level, before Continue
    await _sound.play([Sound.effect(SoundEffect.right), Sound.prompt('feedbackRight')]);
  }

  void _next() {
    if (_index + 1 < _total) {
      final startsReview = _index + 1 == _fixedCount;
      if (startsReview) _planReview();
      setState(() {
        _index++;
        _answered = false;
      });
      _saveResume();
      _sound.play(_introFor(_steps[_index], startsReview: startsReview));
      return;
    }
    final stars = _finish();
    _recordTime();
    _sound.play([Sound.effect(SoundEffect.stars), Sound.prompt('levelDone')]);
    setState(() => _stars = stars);
  }

  /// Saves the level as done, once: when its last step is answered, or when a
  /// skipped last Trace it moves on. The end screen comes with Continue.
  int _finish() {
    final done = _finalStars;
    if (done != null) return done;
    final checked = _steps.where((s) => s.isChecked).length;
    final stars = _finalStars = starsFor(firstTryRight: _firstTryRight, checked: checked);
    if (!widget.practice) {
      widget.progress.clearResume(widget.level.id);
      widget.progress.recordLevel(widget.level.id, stars);
    }
    return stars;
  }

  Future<void> _confirmClose() async {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    _sound.play([Sound.prompt('stopLevelQuestion')]);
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
    if (stop == true && mounted) {
      _saveResume();
      _recordTime();
      Navigator.of(context).pop();
    }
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
                child: LessonProgress(done: _index + (_answered ? 1 : 0), total: _total, closeLabel: t.actionClose, onClose: _confirmClose),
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
                          ListenStep() => _ListenView(step: step, sound: _sound, onContinue: _next),
                          FindStep() => _FindView(
                            step: step,
                            sound: _sound,
                            onSolved: (firstTry, mixedWith) => _found(step, firstTry: firstTry, mixedWith: mixedWith),
                          ),
                          TraceStep() => _TraceView(step: step, onDone: () => _traced(step), onSkip: _next),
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
  const _ListenView({required this.step, required this.sound, required this.onContinue});
  final ListenStep step;
  final SoundQueue sound;
  final VoidCallback onContinue;

  @override
  State<_ListenView> createState() => _ListenViewState();
}

class _ListenViewState extends State<_ListenView> {
  // The level plays the instruction, then the recording once; no auto-advance.
  int _plays = 0;

  void _play() {
    setState(() => _plays++);
    widget.sound.play([Sound.item(widget.step.item)]);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final item = widget.step.item;
    // On a short, wide screen (a phone on its side) the card is one size smaller
    // and sits beside the button, so both fit without scrolling (tracker P0-20).
    final screen = MediaQuery.sizeOf(context);
    final sideways = screen.width > screen.height && screen.height < 600;
    final title = Text(t.stepListen, style: md.text.title, textAlign: TextAlign.center);
    final card = LetterCard(
      glyph: item.text,
      semanticsLabel: item.nameFor(Localizations.localeOf(context)),
      size: switch ((item.kind == ItemKind.letter, sideways)) {
        (true, false) => QaidaSize.xl,
        (true, true) || (false, false) => QaidaSize.lg,
        (false, true) => QaidaSize.md,
      },
      playLabel: t.actionListenAgain,
      playCount: _plays,
      onPlay: _play,
    );
    final next = ChunkyButton(label: t.actionContinue, icon: Icons.arrow_forward_rounded, onPressed: widget.onContinue);
    if (sideways) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          card,
          const SizedBox(width: MdSpace.s6),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                title,
                const SizedBox(height: MdSpace.s5),
                next,
              ],
            ),
          ),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        title,
        const SizedBox(height: MdSpace.s5),
        card,
        const SizedBox(height: MdSpace.s6),
        next,
      ],
    );
  }
}

class _FindView extends StatefulWidget {
  const _FindView({required this.step, required this.sound, required this.onSolved});
  final FindStep step;
  final SoundQueue sound;
  final void Function(bool firstTry, String? mixedWith) onSolved;

  @override
  State<_FindView> createState() => _FindViewState();
}

class _FindViewState extends State<_FindView> {
  final Set<String> _missed = {};
  int _misses = 0;
  bool _solved = false;

  String? _firstWrong;

  void _tap(Item choice) {
    if (_solved) return;
    if (choice.id == widget.step.item.id) {
      setState(() => _solved = true);
      widget.onSolved(_misses == 0, _firstWrong);
      return;
    }
    // A wrong tap never ends the round: the tile turns try-again, and the child
    // hears the item they picked, then the one to find, one after the other, so
    // the two can be told apart (P1-22).
    setState(() {
      _missed.add(choice.id);
      _misses++;
      _firstWrong ??= choice.text;
    });
    widget.sound.play([
      Sound.effect(SoundEffect.tryAgain),
      Sound.item(choice),
      Sound.prompt('feedbackTryAgain'),
      Sound.item(widget.step.item),
    ]);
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
        PlayButton(label: t.actionListenAgain, onTap: () => widget.sound.play([Sound.item(target)])),
        const SizedBox(height: MdSpace.s5),
        Wrap(
          // Same tile order in every language: the child matches shapes, not reading order.
          textDirection: TextDirection.ltr,
          alignment: WrapAlignment.center,
          spacing: MdSpace.s4,
          runSpacing: MdSpace.s4,
          children: [
            for (final c in widget.step.choices)
              PulseOnce(
                // After 2 misses the right tile gently pulses.
                active: !_solved && _misses >= 2 && c.id == target.id,
                child: ChoiceTile(
                  glyph: c.text,
                  state: stateOf(c),
                  semanticsLabel: c.nameFor(locale),
                  tryAgainLabel: t.feedbackTryAgain,
                  onTap: () => _tap(c),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _TraceView extends StatefulWidget {
  const _TraceView({required this.step, required this.onDone, required this.onSkip});
  final TraceStep step;
  final VoidCallback onDone;

  /// Moves on without tracing: offered after a few missed strokes or dot taps
  /// (tracker P0-20), and at once with a screen reader. Whether switch access
  /// counts as accessible navigation is checked on phones (P1-16).
  final VoidCallback onSkip;

  /// Missed strokes before Continue appears. Trace it does not count for stars.
  static const missesBeforeSkip = 3;

  @override
  State<_TraceView> createState() => _TraceViewState();
}

class _TraceViewState extends State<_TraceView> {
  int _misses = 0;
  bool _done = false;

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
          letter: widget.step.strokes,
          semanticsLabel: t.traceLabel(widget.step.item.nameFor(Localizations.localeOf(context))),
          onComplete: () {
            setState(() => _done = true);
            widget.onDone();
          },
          onMiss: () => setState(() => _misses++),
        ),
        // With a screen reader there are no strokes to miss, so
        // Continue is there from the start.
        if (!_done && (_misses >= _TraceView.missesBeforeSkip || MediaQuery.accessibleNavigationOf(context))) ...[
          const SizedBox(height: MdSpace.s5),
          ChunkyButton(label: t.actionContinue, tone: ChunkyTone.neutral, icon: Icons.arrow_forward_rounded, onPressed: widget.onSkip),
        ],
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
              StarRow(earned: stars, size: 56, celebrate: true),
              const SizedBox(height: MdSpace.s7),
              ChunkyButton(label: t.actionContinue, icon: Icons.arrow_forward_rounded, onPressed: onContinue),
            ],
          ),
        ),
      ),
    );
  }
}
