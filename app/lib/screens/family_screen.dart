// The family session (Hg, 2026-12-23): the child, a grown-up and the tutor together. The
// child says who is with them; the tutor leads, giving each a turn to read, then things to
// do together. The grown-up answers with buttons. The tutor never judges the reading,
// there is no microphone, and its words come only from the lines written in advance
// (lib/tutor/).
import 'package:material_ui/material_ui.dart';

import '../audio/lesson_audio.dart';
import '../audio/sound_queue.dart';
import '../content/model.dart';
import '../design/components/green_banner.dart';
import '../design/components/md_components.dart';
import '../design/components/round_buttons.dart';
import '../design/grove/breeze.dart';
import '../design/grove/grove_backdrop.dart';
import '../design/icons.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../progress/progress_store.dart';
import '../tutor/family_session.dart';
import '../tutor/tutor_lines.dart';

class FamilyScreen extends StatefulWidget {
  const FamilyScreen({
    super.key,
    required this.letter,
    required this.items,
    required this.known,
    required this.lines,
    required this.audio,
    this.game = 'draw',
    this.first = true,
    this.company = const {},
    this.childName = '',
    this.girl = false,
  });

  /// The letter just learned, by its tutor id, with its shapes in this level.
  final String letter;
  final List<Item> items;

  /// Those and the letters before it, for a game with several.
  final List<Item> known;

  /// What they do together after reading (TeachingMethod.familyGames).
  final String game;

  /// The tutor says who it is at the family's first session.
  final bool first;

  /// Who sat here last time: already picked.
  final Set<FamilyMember> company;
  final TutorLines lines;
  final LessonAudio audio;
  final String childName;
  final bool girl;

  static Key memberKey(FamilyMember m) => Key('family-member-${m.name}');

  /// Pops with who sat together when they read to the end, or else with null.
  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  late final SoundQueue _sound = SoundQueue(widget.audio);
  late final FamilySession _session = FamilySession(widget.letter, game: widget.game, first: widget.first);
  late final Set<FamilyMember> _company = {...widget.company};
  final _scroll = ScrollController();

  /// Whether the tutor's voice is recorded. Until then its words are read from the
  /// screen, and "Say it again" is not offered.
  bool _voiced = false;

  TutorSpeech _speech(TutorTurn turn) => widget.lines.say(turn.line, letter: turn.letter, name: widget.childName, girl: widget.girl);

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
    _scroll.dispose();
    super.dispose();
  }

  void _say() {
    _sound.play([
      for (final turn in _session.current) Sound.clips(_speech(turn).clips),
      // "Listen to the letter, then say it together": the reciter gives the model.
      if (_session.current.last.line == 'fam_again') Sound.item(widget.items.first),
    ]);
  }

  void _answer(FamilyAnswer a) {
    setState(() => _session.answer(a));
    if (_scroll.hasClients) _scroll.jumpTo(0); // the tutor's new words come first
    _say();
  }

  bool get _held => _session.finished && _session.readTogether;

  void _leave() => Navigator.of(context).pop(_held ? _company : null);

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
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
                      controller: _scroll,
                      padding: const EdgeInsetsDirectional.all(MdSpace.s4),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
                        child: Container(
                          padding: const EdgeInsetsDirectional.all(MdSpace.s4),
                          decoration: BoxDecoration(color: md.colors.surfaceRaised, borderRadius: MdRadius.rXl, boxShadow: MdShadow.large),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              MdProgressBar(value: _session.progress),
                              const SizedBox(height: MdSpace.s4),
                              _tutorSays(context),
                              const SizedBox(height: MdSpace.s4),
                              if (_session.asksWhoIsHere) ..._whoIsHere(context) else if (!_session.finished) ..._turn(context),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Always in sight, however long the tutor's words are.
                Container(
                  width: double.infinity,
                  color: md.colors.surfaceRaised,
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s4, vertical: MdSpace.s2),
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
                      child: Column(mainAxisSize: MainAxisSize.min, children: _buttons(context)),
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

  List<Widget> _buttons(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    if (_session.finished) return [ChunkyButton(label: t.actionContinue, icon: MdIcons.arrowForward, onPressed: _leave)];
    if (_session.asksWhoIsHere) {
      return [
        ChunkyButton(
          label: t.familyStart,
          icon: MdIcons.play,
          onPressed: _company.any((m) => m.grownUp) ? () => _answer(FamilyAnswer.yes) : null,
        ),
        TextButton(onPressed: () => _answer(FamilyAnswer.no), child: Text(t.familyNobody)),
      ];
    }
    return [
      Text(t.familyGrownUp, style: md.text.caption, textAlign: TextAlign.center),
      const SizedBox(height: MdSpace.s2),
      Row(
        children: [
          Expanded(
            child: ChunkyButton(label: t.familyYes, onPressed: () => _answer(FamilyAnswer.yes)),
          ),
          const SizedBox(width: MdSpace.s3),
          Expanded(
            child: ChunkyButton(label: t.familyNo, tone: ChunkyTone.neutral, onPressed: () => _answer(FamilyAnswer.no)),
          ),
        ],
      ),
      Wrap(
        alignment: WrapAlignment.center,
        children: [
          if (_voiced) TextButton(onPressed: () => _answer(FamilyAnswer.again), child: Text(t.familyAgain)),
          TextButton(onPressed: () => _answer(FamilyAnswer.stop), child: Text(t.familyStop)),
        ],
      ),
    ];
  }

  /// The tutor, with its words beside it.
  Widget _tutorSays(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final locale = Localizations.localeOf(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            CircleAvatar(
              radius: MdSpace.s5,
              backgroundColor: md.colors.brand,
              child: Icon(MdIcons.leaf, color: md.colors.onBrand),
            ),
            const SizedBox(height: MdSpace.s1),
            Text(t.familyTutor, style: md.text.caption),
          ],
        ),
        const SizedBox(width: MdSpace.s3),
        Expanded(
          child: Container(
            padding: const EdgeInsetsDirectional.all(MdSpace.s3),
            decoration: BoxDecoration(color: md.colors.brandSoft, borderRadius: MdRadius.rLg),
            child: Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _session.current.map((turn) => _speech(turn).text).join('\n'),
                    // The tutor speaks Arabic in every interface language.
                    textDirection: TextDirection.rtl,
                    style: md.text.heading.copyWith(fontFamily: MdFonts.cairo, height: 1.8),
                  ),
                  // What it means, for a family that does not read Arabic.
                  if (locale.languageCode != 'ar') ...[
                    const SizedBox(height: MdSpace.s2),
                    Text(
                      _session.current.map((turn) => t.familySays(turn.line, widget.items.first.nameFor(locale))).join('\n'),
                      style: md.text.body,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _whoIsHere(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final c = md.colors;
    return [
      Wrap(
        alignment: WrapAlignment.center,
        spacing: MdSpace.s2,
        runSpacing: MdSpace.s2,
        children: [
          for (final m in FamilyMember.values)
            if (_company.contains(m) case final here)
              Semantics(
                button: true,
                selected: here,
                child: Material(
                  key: FamilyScreen.memberKey(m),
                  color: here ? c.brandSoft : c.surfaceRaised,
                  shape: RoundedRectangleBorder(
                    borderRadius: MdRadius.rMd,
                    side: BorderSide(color: here ? c.brand : c.line, width: 2),
                  ),
                  child: InkWell(
                    borderRadius: MdRadius.rMd,
                    onTap: () => setState(() => here ? _company.remove(m) : _company.add(m)),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: MdSize.tapKid, minWidth: 124),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s3),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(here ? MdIcons.checkCircle : MdIcons.person, color: here ? c.brand : c.inkMuted),
                            const SizedBox(width: MdSpace.s2),
                            Text(t.familyMember(m.name), style: md.text.label),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
        ],
      ),
    ];
  }

  List<Widget> _turn(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final locale = Localizations.localeOf(context);
    final items = _session.showsAll ? widget.known : widget.items;
    final child = widget.childName.isEmpty ? t.familyChild(widget.girl ? 'girl' : 'boy') : widget.childName;
    final elders = _company.where((m) => m.grownUp);
    final elder = elders.length == 1 ? t.familyMember(elders.single.name) : t.familyElder;
    return [
      Center(
        child: _TurnSign(
          together: _session.turn == FamilyTurn.together,
          label: switch (_session.turn) {
            FamilyTurn.child => t.familyTurnOf(child),
            FamilyTurn.grownUp => t.familyTurnOf(elder),
            FamilyTurn.together => t.familyTogether,
          },
        ),
      ),
      const SizedBox(height: MdSpace.s2),
      Wrap(
        textDirection: TextDirection.rtl,
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: MdSpace.s2,
        children: [
          for (final item in items)
            InkWell(
              borderRadius: MdRadius.rMd,
              onTap: () => _sound.play([Sound.item(item)]),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s3),
                child: QaidaText(
                  item.text,
                  size: items.length == 1
                      ? QaidaSize.lg
                      : items.length < 7
                      ? QaidaSize.md
                      : QaidaSize.sm,
                  semanticsLabel: item.nameFor(locale),
                ),
              ),
            ),
        ],
      ),
      Text(
        t.familyHear,
        style: md.text.caption.copyWith(color: md.colors.inkMuted),
        textAlign: TextAlign.center,
      ),
    ];
  }
}

/// Whose turn it is.
class _TurnSign extends StatelessWidget {
  const _TurnSign({required this.together, required this.label});
  final bool together;
  final String label;

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s4, vertical: MdSpace.s1),
      decoration: BoxDecoration(color: md.colors.brand, borderRadius: MdRadius.rLg),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(together ? MdIcons.people : MdIcons.person, color: md.colors.onBrand, size: MdSize.iconSm),
          const SizedBox(width: MdSpace.s2),
          Flexible(
            child: Text(label, style: md.text.label.copyWith(color: md.colors.onBrand)),
          ),
        ],
      ),
    );
  }
}
