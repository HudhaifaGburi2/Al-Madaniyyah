// The parent area, behind the parent gate (tracker P1-10, P1-11, P1-12, G-11).
// Grown-up words in full sentences, 48px targets, the system's text size; facts
// and one suggestion, never grades or comparing children.
import 'package:material_ui/material_ui.dart';

import '../design/icons.dart';

import '../audio/lesson_audio.dart';
import '../content/library.dart';
import '../design/components/green_banner.dart' show MdProgressBar;
import '../design/components/language_picker.dart';
import '../design/components/parent_gate.dart';
import '../design/components/profile_avatar.dart';
import '../design/components/round_buttons.dart';
import '../design/locales.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../progress/progress_store.dart';
import 'ask_tutor_screen.dart';
import 'child_editor.dart';
import 'child_screen.dart';
import 'gift_card.dart';
import 'gift_words.dart';
import 'voice_consent.dart';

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
  static const askTutorKey = Key('parent-ask-tutor');
  static const effectsKey = Key('parent-effects');
  static const allOpenKey = Key('all-open');
  static const speakingKey = Key('parent-speaking');
  static const followPhoneKey = Key('parent-follow-phone');
  static const giftsKey = Key('parent-gifts');
  static const withdrawKey = Key('parent-withdraw');
  static Key childKey(String profileId) => Key('parent-child-$profileId');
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
                    _Gifts(progress: progress, content: content),
                    _Children(progress: progress, content: content, audio: audio),
                    const SizedBox(height: MdSpace.s6),
                    Card(
                      child: ListTile(
                        key: askTutorKey,
                        leading: Icon(MdIcons.leaf, color: md.colors.brandStrong),
                        title: Text(t.askTutor, style: md.text.label),
                        subtitle: Text(t.askTutorOpen),
                        trailing: const Icon(MdIcons.chevronForward),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AskTutorScreen())),
                      ),
                    ),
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

class _Children extends StatelessWidget {
  const _Children({required this.progress, required this.content, required this.audio});
  final ProgressStore progress;
  final ContentLibrary content;
  final LessonAudio audio;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final c = md.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ParentHeading(t.childrenTitle),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final child in progress.profiles) ...[
                if (child != progress.profiles.first) Divider(height: 1, color: c.line),
                if ((childName(t, md.locale, progress, child), stepsOf(content, child)) case (final name, (final done, final total)))
                  InkWell(
                    key: ParentScreen.childKey(child.id),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ChildScreen(childId: child.id, progress: progress, content: content, audio: audio),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s3, vertical: MdSpace.s3),
                      child: Row(
                        children: [
                          ProfileAvatar(index: child.avatar, semanticsLabel: t.avatarName('${child.avatar}')),
                          const SizedBox(width: MdSpace.s3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(name, style: md.text.label),
                                if (child == progress.active) Text(t.playingNow, style: md.text.caption.copyWith(color: c.brandStrong)),
                                const SizedBox(height: MdSpace.s1),
                                MdProgressBar(value: total == 0 ? 0 : done / total),
                                const SizedBox(height: MdSpace.s1),
                                Text(t.childProgressOf(mdDigits(done, md.locale), mdDigits(total, md.locale)), style: md.text.caption),
                              ],
                            ),
                          ),
                          IconButton(
                            key: ParentScreen.editKey(child.id),
                            tooltip: t.editChild(name),
                            constraints: const BoxConstraints(minWidth: MdSize.tapParent, minHeight: MdSize.tapParent),
                            icon: const Icon(MdIcons.pencil),
                            onPressed: () => editChild(context, progress, child),
                          ),
                          const Icon(MdIcons.chevronForward),
                        ],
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
            onPressed: () => addChild(context, progress),
            icon: const Icon(MdIcons.add),
            label: Text(t.addChild),
          ),
        ],
      ],
    );
  }
}

/// The fruits to give, one for each child at most; any others are on the child's page.
class _Gifts extends StatelessWidget {
  const _Gifts({required this.progress, required this.content});
  final ProgressStore progress;
  final ContentLibrary content;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final waiting = [for (final child in progress.profiles) ?progress.waitingGifts.where((g) => g.$1 == child).firstOrNull];
    if (waiting.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ParentHeading(t.fruitTitle),
        for (final (child, gift) in waiting)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: MdSpace.s3),
            child: GiftCard(progress: progress, content: content, child: child, gift: gift),
          ),
        Text(t.fruitCare, style: MdTheme.of(context).text.caption),
        const SizedBox(height: MdSpace.s6),
      ],
    );
  }
}

class _Settings extends StatelessWidget {
  const _Settings({required this.progress});
  final ProgressStore progress;

  void _set(AppSettings Function(AppSettings) change) => progress.updateSettings(change);

  /// Taking the consent back takes the voice consent with it, and the welcome page
  /// stands in front of everything until a parent agrees again.
  Future<void> _withdraw(BuildContext context) async {
    final t = L10n.of(context);
    final navigator = Navigator.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(t.consentWithdrawQuestion, style: MdTheme.of(context).text.body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.actionCancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(t.withdrawConsent)),
        ],
      ),
    );
    if (sure != true) return;
    _set((s) => s.copyWith(withdrawConsent: true, micConsent: false, speakingOn: false));
    navigator.popUntil((r) => r.isFirst);
  }

  Future<void> _turnSpeaking(BuildContext context, bool on) async {
    if (!on) return _set((s) => s.copyWith(speakingOn: false));
    if (progress.settings.micConsent) return _set((s) => s.copyWith(speakingOn: true));
    await askVoiceConsent(context, progress);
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
        ParentHeading(t.settingsTitle),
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
                key: ParentScreen.giftsKey,
                value: s.giftsOn,
                onChanged: (v) => _set((x) => x.copyWith(giftsOn: v)),
                title: Text(t.fruitSwitch),
                subtitle: Text(t.fruitSwitchNote),
              ),
              SwitchListTile(
                key: ParentScreen.allOpenKey,
                value: s.allOpen,
                onChanged: (v) => _set((x) => x.copyWith(allOpen: v)),
                title: Text(t.allLessonsOpen),
                subtitle: Text(t.allLessonsOpenNote),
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
                        // Withdrawing turns off the speaking checks with it.
                        onPressed: () => _set((x) => x.copyWith(micConsent: false, speakingOn: false)),
                        child: Text(t.withdrawConsent),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: MdSpace.s5),
        ParentHeading(t.languageTitle),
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
        ParentHeading(t.privacyTitle),
        Text(t.privacyNote, style: md.text.body),
        if (s.consentDay case final day?) ...[
          const SizedBox(height: MdSpace.s4),
          Card(
            child: ListTile(
              leading: Icon(MdIcons.shieldCheck, color: md.colors.brand),
              title: Text(t.consentCardTitle, style: md.text.label),
              subtitle: Text(t.consentGivenOn(dayWords(context, day))),
              trailing: TextButton(key: ParentScreen.withdrawKey, onPressed: () => _withdraw(context), child: Text(t.withdrawConsent)),
            ),
          ),
        ],
      ],
    );
  }
}
