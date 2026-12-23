// The family session (Hg, 2026-12-23): after a row of letters the tutor asks for a
// grown-up, the family reads the letters together from the book, and the grown-up
// answers with buttons. The tutor never judges the reading, there is no microphone,
// and its words come only from the lines written in advance (lib/tutor/).
import 'package:material_ui/material_ui.dart';

import '../audio/lesson_audio.dart';
import '../audio/sound_queue.dart';
import '../content/model.dart';
import '../design/components/letter_card.dart';
import '../design/components/md_components.dart';
import '../design/components/round_buttons.dart';
import '../design/grove/breeze.dart';
import '../design/grove/grove_backdrop.dart';
import '../design/icons.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../tutor/family_session.dart';
import '../tutor/tutor_lines.dart';

class FamilyScreen extends StatefulWidget {
  const FamilyScreen({super.key, required this.letters, required this.lines, required this.audio, this.childName = '', this.girl = false});

  /// The letters to read together, each with the shapes the child has met.
  final Map<String, List<Item>> letters;
  final TutorLines lines;
  final LessonAudio audio;
  final String childName;
  final bool girl;

  /// Pops with true when the family read together to the end.
  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  late final SoundQueue _sound = SoundQueue(widget.audio);
  late final FamilySession _session = FamilySession(widget.letters.keys.toList());

  /// Whether the tutor's voice is recorded. Until then its words are read from the
  /// screen, and "Say it again" is not offered.
  bool _voiced = false;

  TutorSpeech _speech(TutorTurn turn) => widget.lines.say(turn.line, letter: turn.letter, name: widget.childName, girl: widget.girl);

  List<Item> get _shapes => widget.letters[_session.current.last.letter] ?? const [];
  Item? get _letter => _shapes.firstOrNull;

  @override
  void initState() {
    super.initState();
    _say();
    widget.audio.hasClip(_speech(_session.current.first).clips.first).then((v) {
      if (mounted && v) setState(() => _voiced = true);
    });
  }

  @override
  void dispose() {
    _sound.stop();
    super.dispose();
  }

  void _say() {
    final letter = _letter;
    _sound.play([
      for (final turn in _session.current) Sound.clips(_speech(turn).clips),
      // "Listen to the letter, then say it together": the reciter gives the model.
      if (letter != null && _session.current.last.line == 'fam_again') Sound.item(letter),
    ]);
  }

  void _answer(FamilyAnswer a) {
    setState(() => _session.answer(a));
    _say();
  }

  void _leave() => Navigator.of(context).pop(_session.finished && _session.readTogether);

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final letter = _letter;
    return Scaffold(
      backgroundColor: MdGrove.sky,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Breeze(child: GroveBackdrop(cheering: _session.finished)),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(MdSpace.s3, MdSpace.s2, MdSpace.s3, 0),
                  child: Row(
                    children: [
                      MdCloseButton(label: t.actionClose, onTap: _leave),
                      Expanded(
                        child: Text(t.familySession, style: md.text.title, textAlign: TextAlign.center),
                      ),
                      const SizedBox(width: MdSize.tapKid),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsetsDirectional.all(MdSpace.s4),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
                        child: Container(
                          padding: const EdgeInsetsDirectional.all(MdSpace.s5),
                          decoration: BoxDecoration(color: md.colors.surfaceRaised, borderRadius: MdRadius.rXl, boxShadow: MdShadow.large),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (letter != null) ...[
                                Wrap(
                                  textDirection: TextDirection.rtl,
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: MdSpace.s5,
                                  children: [
                                    for (final shape in _shapes)
                                      QaidaText(
                                        shape.text,
                                        size: _shapes.length == 1 ? QaidaSize.lg : QaidaSize.md,
                                        semanticsLabel: shape.nameFor(Localizations.localeOf(context)),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: MdSpace.s3),
                                Center(
                                  child: PlayButton(label: t.actionListenAgain, onTap: () => _sound.play([Sound.item(letter)])),
                                ),
                                const SizedBox(height: MdSpace.s3),
                              ],
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  _session.current.map((turn) => _speech(turn).text).join('\n'),
                                  // The tutor speaks Arabic in every interface language.
                                  textDirection: TextDirection.rtl,
                                  textAlign: TextAlign.center,
                                  style: md.text.heading.copyWith(fontFamily: MdFonts.cairo, height: 1.8),
                                ),
                              ),
                              const SizedBox(height: MdSpace.s5),
                              if (_session.finished)
                                ChunkyButton(label: t.actionContinue, icon: MdIcons.arrowForward, onPressed: _leave)
                              else ...[
                                Text(
                                  t.familyGrownUp,
                                  style: md.text.caption.copyWith(color: md.colors.inkMuted),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: MdSpace.s2),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ChunkyButton(label: t.familyYes, onPressed: () => _answer(FamilyAnswer.yes)),
                                    ),
                                    const SizedBox(width: MdSpace.s3),
                                    Expanded(
                                      child: ChunkyButton(
                                        label: t.familyNo,
                                        tone: ChunkyTone.neutral,
                                        onPressed: () => _answer(FamilyAnswer.no),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: MdSpace.s2),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  children: [
                                    if (_voiced) TextButton(onPressed: () => _answer(FamilyAnswer.again), child: Text(t.familyAgain)),
                                    TextButton(onPressed: () => _answer(FamilyAnswer.stop), child: Text(t.familyStop)),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
