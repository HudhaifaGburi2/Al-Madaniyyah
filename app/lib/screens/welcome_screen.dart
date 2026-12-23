// The parents' page, before a child can open anything (Hg, 2026-12-23): what the app
// does and keeps, one button to agree behind the parent gate, and then the family's
// children. It comes back only when a parent takes the consent back.
import 'package:material_ui/material_ui.dart';

import '../audio/lesson_audio.dart';
import '../design/components/green_banner.dart';
import '../design/components/md_components.dart';
import '../design/components/profile_avatar.dart';
import '../design/icons.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../progress/progress_store.dart';
import 'child_editor.dart';
import 'parent_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.progress, required this.audio});
  final ProgressStore progress;
  final LessonAudio audio;

  /// Tests of the other screens start with the consent given.
  static bool enabled = true;

  static const agreeKey = Key('welcome-agree');
  static const addKey = Key('welcome-add');
  static const continueKey = Key('welcome-continue');

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _agreed = false;

  void _agree() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => GateScreen(
        audio: widget.audio,
        onPassed: (gateContext) {
          setState(() => _agreed = true);
          Navigator.of(gateContext).pop();
        },
      ),
    ),
  );

  void _finish() => widget.progress.updateSettings((s) => s.copyWith(consentDay: widget.progress.today));

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    return Scaffold(
      body: Column(
        children: [
          GreenTitle(overline: t.welcomeOverline, title: _agreed ? t.whoLearnsTitle : t.welcomeTitle),
          Expanded(
            child: SingleChildScrollView(
              key: ValueKey(_agreed),
              padding: const EdgeInsetsDirectional.all(MdSpace.s4),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
                  child: _agreed ? _children(context) : _terms(context),
                ),
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(color: md.colors.surfaceRaised, boxShadow: MdShadow.large),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s5, vertical: MdSpace.s3),
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
                    child: _agreed
                        ? ChunkyButton(
                            key: WelcomeScreen.continueKey,
                            label: t.actionContinue,
                            icon: MdIcons.arrowForward,
                            onPressed: _finish,
                          )
                        : ChunkyButton(key: WelcomeScreen.agreeKey, label: t.welcomeAgree, icon: MdIcons.shieldCheck, onPressed: _agree),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _terms(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(vertical: MdSpace.s2),
            child: Column(
              children: [
                for (final (icon, words) in [
                  (MdIcons.book, t.welcomeLearn),
                  (MdIcons.people, t.welcomeFollow),
                  (MdIcons.nutrition, t.welcomeGifts),
                  (MdIcons.phone, t.welcomeKept),
                  (MdIcons.micOff, t.welcomeNoVoice),
                ])
                  ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: md.colors.brandSoft, shape: BoxShape.circle),
                      child: Icon(icon, color: md.colors.brand, size: MdSize.iconSm),
                    ),
                    title: Text(words, style: md.text.body),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: MdSpace.s4),
        Text(t.welcomeWithdraw, style: md.text.caption, textAlign: TextAlign.center),
      ],
    );
  }

  Widget _children(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final progress = widget.progress;
    return ListenableBuilder(
      listenable: progress,
      builder: (context, _) {
        final named = [
          for (final p in progress.profiles)
            if (p.nickname.isNotEmpty || p.levels.isNotEmpty) p,
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.whoLearnsBody, style: md.text.body),
            const SizedBox(height: MdSpace.s4),
            for (final child in named)
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: MdSpace.s3),
                child: Card(
                  child: ListTile(
                    leading: ProfileAvatar(index: child.avatar, semanticsLabel: t.avatarName('${child.avatar}')),
                    title: Text(childName(t, md.locale, progress, child), style: md.text.label),
                    trailing: IconButton(
                      tooltip: t.editChild(childName(t, md.locale, progress, child)),
                      constraints: const BoxConstraints(minWidth: MdSize.tapParent, minHeight: MdSize.tapParent),
                      icon: const Icon(MdIcons.pencil),
                      onPressed: () => editChild(context, progress, child),
                    ),
                  ),
                ),
              ),
            if (progress.canAddProfile)
              OutlinedButton.icon(
                key: WelcomeScreen.addKey,
                onPressed: () => addChild(context, progress),
                icon: const Icon(MdIcons.add),
                label: Text(t.addChild),
              ),
          ],
        );
      },
    );
  }
}
