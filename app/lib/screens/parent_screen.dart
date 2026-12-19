// The parent area, behind the parent gate (tracker P1-10, P1-11, P1-12, G-11).
// Grown-up words in full sentences, 48px targets, the system's text size; facts
// and one suggestion, never grades or comparing children.
import 'package:material_ui/material_ui.dart';

import '../audio/lesson_audio.dart';
import '../content/library.dart';
import '../design/components/language_picker.dart';
import '../design/components/parent_gate.dart';
import '../design/components/parent_progress.dart';
import '../design/components/profile_avatar.dart';
import '../design/components/round_buttons.dart';
import '../design/locales.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../lesson/levels.dart';
import '../progress/progress_store.dart';
import '../progress/review.dart';
import '../progress/streak.dart';
import 'level_screen.dart';

/// Opens the parent area: straight in while the gate is still open (5 minutes
/// after it was passed), otherwise through the gate first.
Future<void> openParentArea(
  BuildContext context, {
  required ProgressStore progress,
  required ContentLibrary content,
  required LessonAudio audio,
}) {
  Widget area() => ParentScreen(progress: progress, content: content, audio: audio);
  if (progress.parentGateOpen) {
    return Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => area()));
  }
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => GateScreen(
        audio: audio,
        onPassed: (gateContext) {
          progress.parentGatePassed();
          Navigator.of(gateContext).pushReplacement(MaterialPageRoute<void>(builder: (_) => area()));
        },
      ),
    ),
  );
}

class GateScreen extends StatefulWidget {
  const GateScreen({super.key, required this.onPassed, required this.audio});
  final void Function(BuildContext context) onPassed;
  final LessonAudio audio;

  @override
  State<GateScreen> createState() => _GateScreenState();
}

class _GateScreenState extends State<GateScreen> {
  @override
  void initState() {
    super.initState();
    // Spoken too, so a child who cannot read yet knows to fetch a grown-up.
    widget.audio.playPrompt('parentGateHint');
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsetsDirectional.all(MdSpace.s3),
                child: MdCloseButton(label: t.actionClose, onTap: () => Navigator.of(context).pop()),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsetsDirectional.all(MdSpace.s5),
                  child: ParentGate(onPassed: () => widget.onPassed(context)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ParentScreen extends StatelessWidget {
  const ParentScreen({super.key, required this.progress, required this.content, required this.audio});
  final ProgressStore progress;
  final ContentLibrary content;
  final LessonAudio audio;

  static const closeKey = Key('parent-close');
  static const addChildKey = Key('parent-add-child');
  static const effectsKey = Key('parent-effects');
  static const speakingKey = Key('parent-speaking');
  static const donateKey = Key('parent-donate');
  static const followPhoneKey = Key('parent-follow-phone');
  static Key editKey(String profileId) => Key('parent-edit-$profileId');

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    // Leaving the parent area, by Close, the back gesture or Practise together,
    // shuts the gate: the child's screen comes back, and the next visit asks again
    // (ParentGate README; Q-14 as recommended, C-44). Sheets and dialogs on top do
    // not leave it.
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) progress.closeParentGate();
      },
      child: Scaffold(
        body: SafeArea(
          // On a tablet, a centred column as wide as the lesson column, so lines and
          // switches stay together.
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
              child: ListenableBuilder(
                listenable: progress,
                builder: (context, _) => ListView(
                  padding: const EdgeInsetsDirectional.fromSTEB(MdSpace.s4, MdSpace.s3, MdSpace.s4, MdSpace.s7),
                  children: [
                    Row(
                      children: [
                        MdCloseButton(key: closeKey, label: t.actionClose, onTap: () => Navigator.of(context).pop()),
                        const SizedBox(width: MdSpace.s2),
                        Expanded(child: Text(t.parentTitle, style: md.text.title)),
                      ],
                    ),
                    const SizedBox(height: MdSpace.s4),
                    _Children(progress: progress),
                    const SizedBox(height: MdSpace.s6),
                    _Progress(progress: progress, content: content, audio: audio),
                    const SizedBox(height: MdSpace.s6),
                    _Settings(progress: progress),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _nameOf(L10n t, MdLocale m, ProgressStore p, ChildProfile c) =>
    c.nickname.isNotEmpty ? c.nickname : t.unnamedChild(mdDigits(p.profiles.indexOf(c) + 1, m));

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(bottom: MdSpace.s3),
    child: Semantics(header: true, child: Text(text, style: MdTheme.of(context).text.heading)),
  );
}

class _Children extends StatelessWidget {
  const _Children({required this.progress});
  final ProgressStore progress;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final c = md.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(t.childrenTitle),
        Card(
          child: Column(
            children: [
              for (final child in progress.profiles) ...[
                if (child != progress.profiles.first) Divider(height: 1, color: c.line),
                InkWell(
                  onTap: () => progress.switchTo(child.id),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 64),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s3, vertical: MdSpace.s2),
                      child: Row(
                        children: [
                          ProfileAvatar(index: child.avatar, semanticsLabel: t.avatarName('${child.avatar}')),
                          const SizedBox(width: MdSpace.s3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_nameOf(t, md.locale, progress, child), style: md.text.label),
                                if (child == progress.active) Text(t.playingNow, style: md.text.caption.copyWith(color: c.brandStrong)),
                              ],
                            ),
                          ),
                          IconButton(
                            key: ParentScreen.editKey(child.id),
                            tooltip: t.editChild(_nameOf(t, md.locale, progress, child)),
                            constraints: const BoxConstraints(minWidth: MdSize.tapParent, minHeight: MdSize.tapParent),
                            icon: const Icon(Icons.edit_rounded),
                            onPressed: () => _editChild(context, progress, child),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (progress.canAddProfile) ...[
          const SizedBox(height: MdSpace.s3),
          OutlinedButton.icon(
            key: ParentScreen.addChildKey,
            onPressed: () => _editChild(context, progress, null),
            icon: const Icon(Icons.add_rounded),
            label: Text(t.addChild),
          ),
        ],
      ],
    );
  }
}

Future<void> _editChild(BuildContext context, ProgressStore progress, ChildProfile? child) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: MdTheme.of(context).colors.surfaceRaised,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(MdRadius.xl))),
    builder: (_) => _ChildEditor(progress: progress, child: child),
  );
}

class _ChildEditor extends StatefulWidget {
  const _ChildEditor({required this.progress, required this.child});
  final ProgressStore progress;
  final ChildProfile? child;

  @override
  State<_ChildEditor> createState() => _ChildEditorState();
}

class _ChildEditorState extends State<_ChildEditor> {
  late final _name = TextEditingController(text: widget.child?.nickname ?? '');
  late int _avatar = widget.child?.avatar ?? widget.progress.profiles.length % avatarCount;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final child = widget.child;
    if (child == null) {
      widget.progress.addProfile(nickname: _name.text, avatar: _avatar);
    } else {
      widget.progress.editProfile(child.id, nickname: _name.text, avatar: _avatar);
    }
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final child = widget.child!;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(t.deleteChildQuestion(_nameOf(t, md.locale, widget.progress, child)), style: md.text.body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.actionCancel)),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: md.colors.danger),
            child: Text(t.actionDelete),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    // The last child is cleared rather than removed, so the app always has someone to play.
    if (widget.progress.profiles.length == 1) {
      widget.progress.resetProfile(child.id);
    } else {
      widget.progress.removeProfile(child.id);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final c = md.colors;
    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.all(MdSpace.s5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.child == null ? t.addChild : t.editChild(_nameOf(t, md.locale, widget.progress, widget.child!)),
                style: md.text.heading,
              ),
              const SizedBox(height: MdSpace.s4),
              TextField(
                controller: _name,
                maxLength: maxNicknameLength,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: t.nicknameLabel, helperText: t.nicknameHint),
              ),
              const SizedBox(height: MdSpace.s4),
              Text(t.avatarLabel, style: md.text.label),
              const SizedBox(height: MdSpace.s2),
              Wrap(
                spacing: MdSpace.s2,
                runSpacing: MdSpace.s2,
                children: [
                  for (var i = 0; i < avatarCount; i++)
                    Semantics(
                      selected: i == _avatar,
                      button: true,
                      child: InkWell(
                        key: ProfileAvatar.choiceKey(i),
                        customBorder: const CircleBorder(),
                        onTap: () => setState(() => _avatar = i),
                        child: Container(
                          padding: const EdgeInsetsDirectional.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: i == _avatar ? c.brandStrong : Colors.transparent, width: 3),
                          ),
                          child: ProfileAvatar(index: i, semanticsLabel: t.avatarName('$i')),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: MdSpace.s5),
              FilledButton(onPressed: _save, child: Text(t.actionSave)),
              if (widget.child != null) ...[
                const SizedBox(height: MdSpace.s2),
                TextButton(
                  onPressed: _delete,
                  style: TextButton.styleFrom(foregroundColor: c.danger, minimumSize: const Size(MdSize.tapParent, MdSize.tapParent)),
                  child: Text(t.actionDelete),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.progress, required this.content, required this.audio});
  final ProgressStore progress;
  final ContentLibrary content;
  final LessonAudio audio;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final locale = Localizations.localeOf(context);
    final child = progress.active;
    final stars = child.levels.values.fold(0, (a, b) => a + b);
    final streak = streakOf(child.days, today: progress.today, firstDayOfWeek: MaterialLocalizations.of(context).firstDayOfWeekIndex);
    final missed = [
      for (final key in topMissed(child.items, keep: (k) => content.itemByKey(k) != null))
        if (content.itemByKey(key) case final found?) (key, found),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(t.progressTitle),
        ParentProgress(
          summary:
              '${t.progressSummary(mdDigits(child.levels.length, md.locale), mdDigits(stars, md.locale))}\n${t.streakTitle(streak.count)}',
          items: [
            for (final (key, found) in missed)
              ProgressRow(
                glyph: found.item.text,
                name: found.item.nameFor(locale),
                status: switch (statusOf(child.items[key])) {
                  ItemStatus.mastered => MasteryStatus.mastered,
                  ItemStatus.practise => MasteryStatus.practise,
                  ItemStatus.fresh => MasteryStatus.fresh,
                },
                mixedWith: child.items[key]?.mixedWith,
              ),
          ],
        ),
        const SizedBox(height: MdSpace.s3),
        if (missed.isEmpty)
          Text(t.nothingMissed, style: md.text.body)
        else ...[
          Text(t.keepsMissing, style: md.text.caption),
          const SizedBox(height: MdSpace.s2),
          FilledButton.icon(
            onPressed: () async {
              final first = missed.first.$2;
              final navigator = Navigator.of(context);
              // The phone goes to the child: the gate's 5 minutes end now, and when
              // the level ends, by Continue or Stop, the child is back on the map,
              // never in the parent area (G-11).
              progress.closeParentGate();
              await navigator.push(
                MaterialPageRoute<void>(
                  builder: (_) => LevelScreen(
                    level: LevelPlan(
                      id: 'practice',
                      number: 0,
                      sectionId: first.section.id,
                      pageId: first.page.id,
                      items: [for (final (_, f) in missed) f.item],
                      itemKeys: [for (final (key, _) in missed) key],
                    ),
                    section: first.section,
                    content: content,
                    progress: progress,
                    audio: audio,
                    practice: true,
                  ),
                ),
              );
              navigator.popUntil((route) => route.isFirst);
            },
            icon: const Icon(Icons.replay_rounded),
            label: Text(t.practiseTogether),
          ),
        ],
      ],
    );
  }
}

class _Settings extends StatelessWidget {
  const _Settings({required this.progress});
  final ProgressStore progress;

  void _set(AppSettings Function(AppSettings) change) => progress.updateSettings(change);

  Future<void> _turnSpeaking(BuildContext context, bool on) async {
    if (!on) return _set((s) => s.copyWith(speakingOn: false));
    if (progress.settings.micConsent) return _set((s) => s.copyWith(speakingOn: true));
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final agreed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true, // the full consent text, on a small phone too
      backgroundColor: md.colors.surfaceRaised,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(MdRadius.xl))),
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.all(MdSpace.s5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.micConsentTitle, style: md.text.heading),
              const SizedBox(height: MdSpace.s3),
              Text(t.micConsentBody, style: md.text.body),
              const SizedBox(height: MdSpace.s5),
              FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.actionAgree)),
              const SizedBox(height: MdSpace.s2),
              OutlinedButton(onPressed: () => Navigator.pop(context, false), child: Text(t.actionNotNow)),
            ],
          ),
        ),
      ),
    );
    if (agreed == true) _set((s) => s.copyWith(micConsent: true, speakingOn: true));
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final s = progress.settings;
    final current = mdLocaleFor(Localizations.localeOf(context));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(t.settingsTitle),
        Text(t.dailyLimit, style: md.text.label),
        const SizedBox(height: MdSpace.s2),
        SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            for (final m in dailyLimitChoices)
              ButtonSegment(value: m, label: Text(m == 0 ? t.limitOff : t.limitMinutes(mdDigits(m, md.locale)))),
          ],
          selected: {s.dailyLimitMinutes},
          onSelectionChanged: (v) => _set((x) => x.copyWith(dailyLimitMinutes: v.single)),
        ),
        const SizedBox(height: MdSpace.s4),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                key: ParentScreen.effectsKey,
                value: s.effectsOn,
                onChanged: (v) => _set((x) => x.copyWith(effectsOn: v)),
                title: Text(t.soundEffects),
                subtitle: Text(t.soundEffectsNote),
              ),
              SwitchListTile(
                key: ParentScreen.speakingKey,
                value: s.speakingOn,
                onChanged: (v) => _turnSpeaking(context, v),
                title: Text(t.speakingChecks),
                subtitle: Text('${t.speakingNote} ${t.speakingNotReady}'),
              ),
              if (s.micConsent)
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s4, vertical: MdSpace.s1),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: MdSpace.s3,
                    children: [
                      Text(t.micConsentGiven, style: md.text.body),
                      TextButton(
                        // Withdrawing turns off the speaking checks and donating with it.
                        onPressed: () => _set((x) => x.copyWith(micConsent: false, speakingOn: false, donateRecordings: false)),
                        child: Text(t.withdrawConsent),
                      ),
                    ],
                  ),
                ),
              // Donating comes with P2-10. Until then the switch is shown off and cannot
              // be turned on, so it never promises what this version does not do
              // (Q-13 as recommended, C-43). P2-10 brings back: value s.donateRecordings,
              // on only after the microphone consent, with t.donateNote / t.donateNeedsMic.
              SwitchListTile(
                key: ParentScreen.donateKey,
                value: false,
                onChanged: null,
                title: Text(t.donateTitle),
                subtitle: Text(t.donateNotReady),
              ),
            ],
          ),
        ),
        const SizedBox(height: MdSpace.s5),
        _Heading(t.languageTitle),
        Card(
          child: SwitchListTile(
            key: ParentScreen.followPhoneKey,
            value: s.localeTag == null,
            // Off keeps the language shown now; picking one below turns it off too.
            onChanged: (v) => _set((x) => v ? x.copyWith(followPhone: true) : x.copyWith(localeTag: current.tag)),
            title: Text(t.languageFollowPhone),
          ),
        ),
        const SizedBox(height: MdSpace.s4),
        SizedBox(
          height: 56.0 * mdReadyLocales.length + 120,
          child: LanguagePicker(
            locales: mdReadyLocales,
            selected: current.locale,
            onSelected: (l) => _set((x) => x.copyWith(localeTag: mdLocaleFor(l).tag)),
          ),
        ),
        const SizedBox(height: MdSpace.s5),
        _Heading(t.privacyTitle),
        Text(t.privacyNote, style: md.text.body),
      ],
    );
  }
}
