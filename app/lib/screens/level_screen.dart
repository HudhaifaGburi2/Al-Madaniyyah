// One level: about 5 minutes of short steps, then the stars.
// Listen and Find it for each item, then Trace it (lib/lesson/steps.dart).
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../design/icons.dart';

import '../audio/lesson_audio.dart';
import '../audio/lines.dart';
import '../audio/sound_queue.dart';
import '../content/library.dart';
import '../content/model.dart';
import '../design/components/lesson_progress.dart';
import '../design/components/letter_card.dart';
import '../design/components/md_components.dart';
import '../design/components/trace_pad.dart';
import '../design/grove/breeze.dart';
import '../design/grove/farm.dart';
import '../design/grove/grove_backdrop.dart';
import '../design/locales.dart';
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
    this.nextLabel,
    this.family,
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

  /// What follows, offered on the stars screen ("Next: Ba"); popping with true asks for it.
  final String? nextLabel;

  /// The letter's fourth step, after listen, find and draw: the family sits together. The
  /// level goes on when it returns, held or not, so a child alone is never kept.
  final Future<void> Function(BuildContext context)? family;

  static Key stageKey(LetterStage stage) => Key('stage-${stage.name}');

  @override
  State<LevelScreen> createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  /// The most one level adds to the daily time, for a phone left on the table.
  static const maxLevelTime = Duration(minutes: 15);

  /// Shuffles this level's choices. Saved with a part-done level so it resumes
  /// with the same steps; tests pass their own seeded Random.
  late final int _seed;
  late final Random _random;
  late final SoundQueue _sound = SoundQueue(widget.audio);
  late final List<LessonStep> _steps = buildSteps(
    widget.level,
    widget.section,
    widget.content.strokes,
    _random,
    mixedWith: _mixedWith,
    itemById: widget.content.itemById,
  );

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

  /// The praise between two drawings of a letter, with the dates falling. Its words need
  /// time to be read, so it lasts as long under reduced motion.
  late final AnimationController _praise = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
    animationBehavior: AnimationBehavior.preserve,
  );
  bool _praising = false;

  String get _childName => widget.progress.active.nickname;
  bool get _girl => widget.progress.active.girl == true;
  int _firstTryRight = 0;
  bool _answered = false;
  bool _timeRecorded = false;
  int? _stars;

  /// Set once the level is saved as done (see [_finish]).
  int? _finalStars;

  int get _total => _fixedCount + _reviewTotal;

  bool _familyAsked = false;

  // Going back to a step (Hg, 2026-12-23) ---------------------------------------

  /// The steps being done again, while the level itself waits where it was: nothing done
  /// again changes its stars, its answers or where it resumes.
  List<LessonStep>? _again;
  int _againAt = 0;
  bool _againAnswered = false;

  /// A letter finished before, or everything opened by a grown-up: its steps open in any order.
  late final bool _free = widget.progress.settings.allOpen || widget.progress.isDone(widget.level.id);

  LessonStep get _step => _again?[_againAt] ?? _steps[_index];
  bool get _stepAnswered => _again == null ? _answered : _againAnswered;

  /// The stage on the screen; null in the questions that end the level.
  LetterStage? get _stage => _again == null && _index >= _fixedCount ? null : LetterStage.of(_step);

  bool get _drawn => _index >= _fixedCount || (_index == _fixedCount - 1 && _answered);

  /// The steps of a stage the child has done already in this level, each item once.
  List<LessonStep> _doneIn(LetterStage stage) {
    final keys = <String>{};
    return [
      for (final s in _steps.take(min(_fixedCount, _index + (_answered ? 1 : 0))))
        if (LetterStage.of(s) == stage && keys.add(s.key))
          // One drawing of each shape, not all ten again.
          if (s is TraceStep) TraceStep(s.item, s.strokes, key: s.key) else s,
    ];
  }

  bool _canOpen(LetterStage stage) =>
      _free ||
      (stage == LetterStage.family ? _drawn : stage == _stage || LetterStage.of(_steps[_index]) == stage || _doneIn(stage).isNotEmpty);

  void _goTo(LetterStage stage) {
    if (_praising || stage == _stage) return;
    if (!_canOpen(stage)) {
      if (stage != LetterStage.family) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(L10n.of(context).familyLocked)));
      return;
    }
    if (stage == LetterStage.family) {
      _familyNow();
      return;
    }
    // Back to where the level waits, when that is the step asked for.
    if (_again != null && !_answered && _index < _fixedCount && LetterStage.of(_steps[_index]) == stage) {
      _endAgain();
      return;
    }
    final done = _doneIn(stage);
    if (done.isNotEmpty) {
      setState(() {
        _again = done;
        _againAt = 0;
        _againAnswered = false;
      });
    } else {
      final ahead = _steps.indexWhere((s) => LetterStage.of(s) == stage);
      if (ahead < 0) return;
      setState(() {
        _again = null;
        _index = ahead;
        _answered = false;
      });
      _saveResume();
    }
    _sound.play(_introFor(_step));
  }

  Future<void> _familyNow() async {
    if (!_familyAsked && _drawn) {
      setState(() => _again = null);
      return _next(); // its own turn has come
    }
    await _sound.stop();
    if (mounted) await widget.family?.call(context);
    if (mounted && !_stepAnswered) _sound.play(_introFor(_step));
  }

  void _nextAgain() {
    if (_againAt + 1 >= _again!.length) return _endAgain();
    setState(() {
      _againAt++;
      _againAnswered = false;
    });
    _sound.play(_introFor(_step));
  }

  /// The level goes on from where it waited.
  void _endAgain() {
    setState(() => _again = null);
    if (_answered) {
      _next();
    } else {
      _sound.play(_introFor(_steps[_index]));
    }
  }

  Future<void> _holdFamily() async {
    if (_familyAsked) return;
    setState(() => _familyAsked = true);
    await _sound.stop();
    if (mounted) await widget.family?.call(context);
  }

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
      _known = [for (final k in seen) ?place(k)].take(max(0, minCheckedSteps - level.distinct.length)).toList();
    }
    _reviewTotal = reviewCount(level, extra: _due.length);
    if (resume != null && resume.index > 0 && resume.index < _total) {
      _missedHere.addAll([for (final id in resume.missed) ?level.items.where((i) => i.id == id).firstOrNull]);
      _firstTryRight = resume.firstTryRight;
      if (resume.index >= _fixedCount) _planReview();
      _index = resume.index;
    }
    _familyAsked = widget.family == null || _index > _fixedCount;
    if (_index == _fixedCount && !_familyAsked) {
      // The app was closed before the family's step.
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await _holdFamily();
        if (mounted) _sound.play(_introFor(_steps[_index], startsReview: true));
      });
      return;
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
      itemById: widget.content.itemById,
    ),
  );

  /// Keeps where the child is, so the level resumes here within a day.
  void _saveResume({bool notify = true}) {
    if (widget.practice || _finalStars != null) return;
    final index = _index + (_answered || _praising ? 1 : 0);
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
    _praise.dispose();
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
      ListenStep(sameLetter: true) => [Sound.line(SpokenLine(LineKey.sameLetter, item: step.item)), Sound.item(step.item)],
      ListenStep() => [Sound.prompt('stepListen'), Sound.item(step.item)],
      FindStep() when step.item.kind == ItemKind.letter => [
        Sound.line(SpokenLine(LineKey.findLetter, item: step.item)),
        Sound.item(step.item),
      ],
      FindStep() => [Sound.prompt('stepFindIt'), Sound.item(step.item)],
      TraceStep() => [Sound.line(SpokenLine(LineKey.drawLetter, item: step.item, childName: _childName, girl: _girl))],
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
    if (_again != null) {
      setState(() => _againAnswered = true);
      return _sound.play([Sound.effect(SoundEffect.right), Sound.prompt('feedbackRight')]);
    }
    if (firstTry) _firstTryRight++;
    // Misses before the review round shape it; later ones are saved as answers only.
    if (!firstTry && _index < _fixedCount && !_missedHere.contains(step.item)) _missedHere.add(step.item);
    widget.progress.recordAnswer(step.key, firstTry: firstTry, mixedWith: mixedWith);
    await _celebrate();
  }

  Future<void> _traced(TraceStep step) async {
    if (_again != null) {
      _praise.forward(from: 0);
      setState(() => _againAnswered = true);
      return _sound.play(_praiseSounds);
    }
    widget.progress.recordTrace(step.key);
    if (step.round == step.rounds) return _celebrate(drawing: true);
    // The same letter again: praise, then a clean pad, with no button in between.
    setState(() => _praising = true);
    final said = _sound.play(_praiseSounds);
    await _praise.forward(from: 0).orCancel.catchError((_) {});
    await said;
    if (!mounted) return;
    _praising = false;
    _next();
  }

  List<Sound> get _praiseSounds => [
    Sound.effect(SoundEffect.right),
    Sound.line(SpokenLine(LineKey.praiseDraw, childName: _childName, girl: _girl)),
  ];

  Future<void> _celebrate({bool drawing = false}) async {
    if (drawing) _praise.forward(from: 0);
    setState(() => _answered = true);
    if (_index + 1 >= _total) _finish(); // the last answer finishes the level, before Continue
    await _sound.play(drawing ? _praiseSounds : [Sound.effect(SoundEffect.right), Sound.prompt('feedbackRight')]);
  }

  Future<void> _next() async {
    if (_again != null) return _nextAgain();
    if (_index + 1 == _fixedCount && !_familyAsked) {
      await _holdFamily();
      if (!mounted) return;
    }
    if (_index + 1 < _total) {
      final startsReview = _index + 1 == _fixedCount;
      if (startsReview) _planReview();
      setState(() {
        _index++;
        _answered = false;
      });
      _saveResume();
      if (_since != null) _sound.play(_introFor(_steps[_index], startsReview: startsReview)); // silent in the background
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
      _newPalm = !widget.progress.isDone(widget.level.id);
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

  bool _newPalm = false;
  String get _who => _girl ? 'girl' : 'boy';

  String _drawText(L10n t, TraceStep step) {
    final name = step.item.calledFor(Localizations.localeOf(context));
    return _childName.isEmpty ? t.drawLetter(_who, name) : t.drawLetterFor(_who, name, _childName);
  }

  String _praiseText(L10n t) => _childName.isEmpty ? t.praiseDraw(_who) : t.praiseDrawFor(_who, _childName);

  /// A child who cannot follow the strokes is never kept: skipping one drawing skips
  /// the rest of that letter's.
  void _skipDrawing() {
    if (_again != null) return _endAgain();
    while (_index + 1 < _fixedCount && _steps[_index + 1] is TraceStep && _steps[_index + 1].key == _steps[_index].key) {
      _index++;
    }
    _next();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final stars = _stars;
    if (stars != null) {
      return Scaffold(
        body: SafeArea(
          child: _LevelComplete(
            stars: stars,
            palm: _newPalm ? widget.level : null,
            who: _who,
            nextLabel: widget.nextLabel,
            onNext: () => Navigator.of(context).pop(true),
            onContinue: () => Navigator.of(context).pop(),
          ),
        ),
      );
    }
    final step = _step;
    // Android back asks the same question as the close button; on iPhone the edge
    // swipe is switched off while a level is open. The stars screen above lets
    // back go freely.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmClose();
      },
      child: Scaffold(
        body: _InGrove(
          drawing: step is TraceStep,
          cheer: _praise,
          cheering: _praising || (_stepAnswered && step is TraceStep),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(MdSpace.s3, MdSpace.s2, MdSpace.s5, 0),
                child: LessonProgress(done: _index + (_answered ? 1 : 0), total: _total, closeLabel: t.actionClose, onClose: _confirmClose),
              ),
              if (widget.family != null) _Stages(at: _stage, canOpen: _canOpen, onTap: _goTo),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsetsDirectional.all(MdSpace.s5),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
                      child: KeyedSubtree(
                        key: _again == null ? ValueKey(_index) : ObjectKey(step),
                        child: switch (step) {
                          ListenStep() => _ListenView(step: step, times: widget.section.method.listen, sound: _sound, onContinue: _next),
                          FindStep() => _FindView(
                            step: step,
                            sound: _sound,
                            onSolved: (firstTry, mixedWith) => _found(step, firstTry: firstTry, mixedWith: mixedWith),
                          ),
                          TraceStep() => _TraceView(
                            step: step,
                            praise: _praiseText(t),
                            praising: _praising,
                            title: _drawText(t, step),
                            onDone: () => _traced(step),
                            onSkip: _skipDrawing,
                            canSkip: widget.progress.settings.allOpen,
                          ),
                        },
                      ),
                    ),
                  ),
                ),
              ),
              if (_stepAnswered)
                TweenAnimationBuilder<Offset>(
                  tween: Tween(begin: const Offset(0, 1), end: Offset.zero),
                  duration: MdMotion.of(context, MdMotion.standard),
                  curve: MdMotion.enter,
                  builder: (context, offset, child) => FractionalTranslation(translation: offset, child: child),
                  child: FeedbackBanner(
                    kind: FeedbackKind.right,
                    message: step is TraceStep ? _praiseText(t) : t.feedbackRight,
                    actionLabel: t.actionContinue,
                    onAction: _next,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The four steps of a letter (Hg, 2026-12-23).
enum LetterStage {
  listen(MdIcons.ear),
  find(MdIcons.search),
  draw(MdIcons.pencil),
  family(MdIcons.people);

  const LetterStage(this.icon);
  final IconData icon;

  static LetterStage of(LessonStep step) => switch (step) {
    ListenStep() => listen,
    FindStep() => find,
    TraceStep() => draw,
  };
}

/// The four steps at the top of a letter. A step already done opens again with a tap; the
/// family's shows a lock until the letter is drawn.
class _Stages extends StatelessWidget {
  const _Stages({required this.at, required this.canOpen, required this.onTap});
  final LetterStage? at;
  final bool Function(LetterStage) canOpen;
  final void Function(LetterStage) onTap;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final c = MdTheme.of(context).colors;
    Widget button(LetterStage stage) {
      final here = stage == at, open = canOpen(stage);
      final locked = !open && stage == LetterStage.family;
      return Semantics(
        button: true,
        enabled: open,
        selected: here,
        label: locked ? '${t.letterStage(stage.name)}. ${t.familyLocked}' : t.letterStage(stage.name),
        excludeSemantics: true,
        child: InkResponse(
          key: LevelScreen.stageKey(stage),
          onTap: () => onTap(stage),
          radius: MdSize.iconMd,
          child: SizedBox(
            width: MdSize.tapKid,
            height: MdSize.tapParent,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: here
                        ? c.brand
                        : open
                        ? c.brandSoft
                        : c.surfaceSunken,
                    border: Border.all(color: open ? c.brand : c.lineStrong, width: 2),
                  ),
                  child: Icon(
                    stage.icon,
                    size: MdSize.iconSm,
                    color: here
                        ? c.onBrand
                        : open
                        ? c.brand
                        : c.lockedInk,
                  ),
                ),
                if (locked)
                  PositionedDirectional(
                    end: 4,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsetsDirectional.all(3),
                      decoration: BoxDecoration(
                        color: c.surfaceRaised,
                        shape: BoxShape.circle,
                        border: Border.all(color: c.lineStrong),
                      ),
                      child: Icon(MdIcons.lock, size: 12, color: c.lockedInk),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsetsDirectional.only(top: MdSpace.s2),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [for (final stage in LetterStage.values) button(stage)]),
    );
  }
}

/// While drawing, the child sits in the palm grove; the other steps are on the plain ground.
class _InGrove extends StatelessWidget {
  const _InGrove({required this.drawing, required this.cheer, required this.cheering, required this.child});
  final bool drawing, cheering;
  final Animation<double> cheer;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      if (drawing)
        Breeze(
          child: GroveBackdrop(cheer: cheer, cheering: cheering),
        ),
      SafeArea(child: child),
    ],
  );
}

/// Small dates that fill as the child goes: times heard, or drawings done.
class _DateCount extends StatelessWidget {
  const _DateCount({required this.done, required this.total});
  final int done, total;

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    return Semantics(
      label: L10n.of(context).stickerCount(mdDigits(done, md.locale), mdDigits(total, md.locale)),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: MdSpace.s2,
        runSpacing: MdSpace.s1,
        children: [
          for (var i = 0; i < total; i++)
            AnimatedContainer(
              duration: MdMotion.of(context, MdMotion.standard),
              width: 16,
              height: 20,
              decoration: ShapeDecoration(
                shape: OvalBorder(side: BorderSide(color: i < done ? md.colors.goldInk : md.colors.lineStrong, width: 1.5)),
                color: i < done ? md.colors.gold : md.colors.surfaceRaised,
              ),
            ),
        ],
      ),
    );
  }
}

class _ListenView extends StatefulWidget {
  const _ListenView({required this.step, required this.times, required this.sound, required this.onContinue});
  final ListenStep step;

  /// Times to hear it before Continue takes the lead (TeachingMethod.listen).
  final int times;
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
    final title = Text(
      widget.step.sameLetter ? t.sameLetterName(item.calledFor(Localizations.localeOf(context))) : t.stepListen,
      style: md.text.title,
      textAlign: TextAlign.center,
    );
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
    // Never locked: before the letter is heard enough, Continue only steps back.
    final heard = min(_plays + 1, widget.times);
    final next = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.times > 1) ...[_DateCount(done: heard, total: widget.times), const SizedBox(height: MdSpace.s4)],
        ChunkyButton(
          label: t.actionContinue,
          tone: heard < widget.times ? ChunkyTone.neutral : ChunkyTone.brand,
          icon: MdIcons.arrowForward,
          onPressed: widget.onContinue,
        ),
      ],
    );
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
        Text(
          target.kind == ItemKind.letter ? t.whereIsLetter(target.calledFor(locale)) : t.stepFindIt,
          style: md.text.title,
          textAlign: TextAlign.center,
        ),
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
  const _TraceView({
    required this.step,
    required this.title,
    required this.praise,
    required this.praising,
    required this.onDone,
    required this.onSkip,
    required this.canSkip,
  });
  final TraceStep step;
  final String title;

  /// Shown in place of the title between two drawings.
  final String praise;
  final bool praising;
  final VoidCallback onDone;

  /// Moves on without tracing: offered after a few missed strokes or dot taps
  /// (tracker P0-20), and at once with a screen reader. Whether switch access
  /// counts as accessible navigation is checked on phones (P1-16).
  final VoidCallback onSkip;

  /// Continue is there from the first drawing: a grown-up opened every lesson.
  final bool canSkip;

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
    final step = widget.step;
    return Container(
      padding: const EdgeInsetsDirectional.all(MdSpace.s4),
      decoration: BoxDecoration(color: md.colors.surfaceRaised, borderRadius: MdRadius.rXl, boxShadow: MdShadow.large),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Both lines keep their room, so the pad does not move when the praise comes.
          Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: widget.praising ? 0 : 1,
                child: Text(widget.title, style: md.text.title, textAlign: TextAlign.center),
              ),
              Opacity(
                opacity: widget.praising ? 1 : 0,
                child: Semantics(
                  liveRegion: widget.praising,
                  child: Text(
                    widget.praise,
                    style: md.text.title.copyWith(color: md.colors.brand),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: MdSpace.s4),
          TracePad(
            letter: widget.step.strokes,
            semanticsLabel: t.traceLabel(widget.step.item.nameFor(Localizations.localeOf(context))),
            onComplete: () {
              setState(() => _done = true);
              widget.onDone();
            },
            onMiss: () => setState(() => _misses++),
          ),
          if (step.rounds > 1) ...[const SizedBox(height: MdSpace.s4), _DateCount(done: step.round - (_done ? 0 : 1), total: step.rounds)],
          // With a screen reader there are no strokes to miss, so
          // Continue is there from the start.
          if (!_done && (widget.canSkip || _misses >= _TraceView.missesBeforeSkip || MediaQuery.accessibleNavigationOf(context))) ...[
            const SizedBox(height: MdSpace.s5),
            ChunkyButton(label: t.actionContinue, tone: ChunkyTone.neutral, icon: MdIcons.arrowForward, onPressed: widget.onSkip),
          ],
        ],
      ),
    );
  }
}

/// The palm of a letter just finished comes up in its corner of the farm.
class _Planted extends StatelessWidget {
  const _Planted({required this.level, required this.who});
  final LevelPlan level;
  final String who;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final item = level.letter ?? level.items.first;
    final name = item.nameFor(Localizations.localeOf(context));
    return Breeze(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsetsDirectional.all(MdSpace.s4),
        decoration: const BoxDecoration(color: MdGrove.nearHill, borderRadius: MdRadius.rLg),
        child: Column(
          children: [
            FarmSpot(
              width: 132,
              glyph: level.items.first.text,
              planted: true,
              semanticsLabel: t.farmPalm(name),
              sways: true,
              growing: true,
            ),
            const SizedBox(height: MdSpace.s3),
            Text(t.palmPlanted(who, name), style: MdTheme.of(context).text.heading, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _LevelComplete extends StatelessWidget {
  const _LevelComplete({
    required this.palm,
    required this.who,
    required this.stars,
    required this.nextLabel,
    required this.onNext,
    required this.onContinue,
  });
  final int stars;

  /// Finished for the first time: its palm is planted in the farm.
  final LevelPlan? palm;
  final String who;
  final String? nextLabel;
  final VoidCallback onNext;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.all(MdSpace.s5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(t.levelDone, style: md.text.display, textAlign: TextAlign.center),
              const SizedBox(height: MdSpace.s5),
              StarRow(earned: stars, size: 56, celebrate: true),
              const SizedBox(height: MdSpace.s5),
              if (palm case final level?) ...[_Planted(level: level, who: who), const SizedBox(height: MdSpace.s5)],
              if (nextLabel case final next?) ...[
                ChunkyButton(label: next, icon: MdIcons.play, onPressed: onNext),
                const SizedBox(height: MdSpace.s3),
              ],
              ChunkyButton(
                label: t.actionContinue,
                tone: nextLabel == null ? ChunkyTone.brand : ChunkyTone.neutral,
                icon: nextLabel == null ? MdIcons.arrowForward : null,
                onPressed: onContinue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
