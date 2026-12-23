// The opening of every session (Hg, 2026-12-23): a walk between the palms to the
// field's gate while the basmala is heard. At the gate the child gives a name the
// first time, a parent may answer about the child's voice, and then the child opens
// the gate and walks in. A tap skips the walk.
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../audio/lesson_audio.dart';
import '../audio/lines.dart';
import '../design/components/md_components.dart';
import '../design/components/profile_avatar.dart';
import '../design/grove/breeze.dart';
import '../design/grove/walk_painter.dart';
import '../design/icons.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../progress/progress_store.dart';
import 'parent_screen.dart';
import 'voice_consent.dart';

class OpeningScreen extends StatefulWidget {
  const OpeningScreen({super.key, required this.progress, required this.audio, required this.onEnter});
  final ProgressStore progress;
  final LessonAudio audio;

  /// The gate is open and the child has walked in.
  final VoidCallback onEnter;

  /// Tests of the other screens start inside the field.
  static bool enabled = true;

  static const walkTime = Duration(milliseconds: 5200);
  static const gateTime = Duration(milliseconds: 1700);
  static const openKey = Key('opening-open');
  static const nameKey = Key('opening-name');
  static const otherKey = Key('opening-other');
  static const voiceKey = Key('opening-voice');

  @override
  State<OpeningScreen> createState() => _OpeningScreenState();
}

enum _Ask { name, voice, open }

class _OpeningScreenState extends State<OpeningScreen> with TickerProviderStateMixin {
  late final AnimationController _walk = AnimationController(vsync: this, duration: OpeningScreen.walkTime);
  late final AnimationController _gate = AnimationController(vsync: this, duration: OpeningScreen.gateTime);
  final _name = TextEditingController();
  bool? _girl;
  late _Ask _ask = widget.progress.active.nickname.isEmpty ? _Ask.name : _afterName;
  bool _started = false;

  /// The name being typed is another child's, not the active one's.
  bool _newChild = false;

  void _someoneElse() => setState(() {
    _newChild = true;
    _name.clear();
    _girl = null;
    _ask = _Ask.name;
  });

  /// The voice question waits for a parent; with no answer it is asked again next time.
  _Ask get _afterName {
    final s = widget.progress.settings;
    return s.micConsent || s.voiceAsked ? _Ask.open : _Ask.voice;
  }

  @override
  void initState() {
    super.initState();
    widget.audio.playLine(const SpokenLine(LineKey.basmala));
    _walk.addStatusListener((_) => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // With less motion asked for, the child is already at the gate.
    MdMotion.reduced(context) ? _walk.value = 1 : _walk.forward();
  }

  @override
  void dispose() {
    _walk.dispose();
    _gate.dispose();
    _name.dispose();
    super.dispose();
  }

  void _saveName() {
    final name = _name.text.trim();
    FocusScope.of(context).unfocus();
    final progress = widget.progress;
    if (_newChild && name.isNotEmpty) {
      progress.switchTo(progress.addProfile(nickname: name, avatar: progress.profiles.length % avatarCount, girl: _girl).id);
    } else if (name.isNotEmpty) {
      progress.editProfile(progress.active.id, nickname: name, girl: _girl);
    }
    _newChild = false;
    setState(() => _ask = _afterName);
  }

  Future<void> _askParent() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GateScreen(
          audio: widget.audio,
          onPassed: (gateContext) async {
            await askVoiceConsent(gateContext, widget.progress);
            if (gateContext.mounted) Navigator.of(gateContext).pop();
          },
        ),
      ),
    );
    if (mounted) setState(() => _ask = _afterName);
  }

  Future<void> _open() async {
    if (_gate.isAnimating) return;
    if (MdMotion.reduced(context)) return widget.onEnter();
    await _gate.forward().orCancel.catchError((_) {});
    if (mounted) widget.onEnter();
  }

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    final arrived = _walk.isCompleted;
    final leaving = _gate.isAnimating || _gate.isCompleted;
    return Scaffold(
      backgroundColor: MdGrove.sky,
      resizeToAvoidBottomInset: false, // the scene stays; only the card moves above the keyboard
      body: Breeze(
        child: Builder(
          builder: (context) => Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                excludeFromSemantics: true,
                behavior: HitTestBehavior.opaque,
                onTap: arrived ? null : () => _walk.value = 1,
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: WalkPainter(walk: _walk, gate: _gate, breeze: Breeze.of(context)),
                  ),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    Container(
                      margin: const EdgeInsetsDirectional.fromSTEB(MdSpace.s4, MdSpace.s4, MdSpace.s4, 0),
                      // The Mushaf font reaches well below its line.
                      padding: const EdgeInsetsDirectional.fromSTEB(MdSpace.s5, 0, MdSpace.s5, MdSpace.s5),
                      decoration: BoxDecoration(color: md.colors.surfaceRaised.withValues(alpha: .92), borderRadius: MdRadius.rXl),
                      child: FittedBox(
                        child: Text(
                          basmalaText,
                          textDirection: TextDirection.rtl,
                          // The Mushaf font's spaces are wide on one short line.
                          style: MdQaidaStyle.glyphSm(md.colors.brand).copyWith(wordSpacing: -MdSpace.s4),
                        ),
                      ),
                    ),
                    Expanded(
                      child: arrived && !leaving
                          ? Padding(
                              padding: EdgeInsetsDirectional.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: SingleChildScrollView(
                                  padding: const EdgeInsetsDirectional.all(MdSpace.s4),
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
                                    child: _Rise(key: ValueKey(_ask), child: _card(context)),
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final nickname = widget.progress.active.nickname;
    return Container(
      padding: const EdgeInsetsDirectional.all(MdSpace.s5),
      decoration: BoxDecoration(color: md.colors.surfaceRaised, borderRadius: MdRadius.rXl, boxShadow: MdShadow.large),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: switch (_ask) {
          _Ask.name => [
            Text(t.openingAskName, style: md.text.title, textAlign: TextAlign.center),
            const SizedBox(height: MdSpace.s4),
            TextField(
              key: OpeningScreen.nameKey,
              controller: _name,
              maxLength: maxNicknameLength,
              textCapitalization: TextCapitalization.words,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(labelText: t.openingNameLabel, counterText: ''),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: MdSpace.s3),
            // Arabic speaks to a boy and a girl differently.
            SegmentedButton<bool>(
              showSelectedIcon: false,
              emptySelectionAllowed: true,
              segments: [
                ButtonSegment(value: false, label: Text(t.childBoy)),
                ButtonSegment(value: true, label: Text(t.childGirl)),
              ],
              selected: {?_girl},
              onSelectionChanged: (v) => setState(() => _girl = v.firstOrNull),
            ),
            const SizedBox(height: MdSpace.s4),
            ChunkyButton(label: t.actionContinue, icon: MdIcons.arrowForward, onPressed: _name.text.trim().isEmpty ? null : _saveName),
            TextButton(
              onPressed: _newChild
                  ? () {
                      _name.clear();
                      _saveName();
                    }
                  : _saveName,
              child: Text(_newChild ? t.actionClose : t.enterWithoutName),
            ),
          ],
          _Ask.voice => [
            Text(
              t.voiceAskOverline,
              style: md.text.caption.copyWith(color: md.colors.brand),
              textAlign: TextAlign.center,
            ),
            Text(t.voiceAskTitle, style: md.text.title, textAlign: TextAlign.center),
            const SizedBox(height: MdSpace.s2),
            Text(t.voiceAskBody, style: md.text.body, textAlign: TextAlign.center),
            const SizedBox(height: MdSpace.s4),
            OutlinedButton(key: OpeningScreen.voiceKey, onPressed: _askParent, child: Text(t.voiceAskAnswer)),
            const SizedBox(height: MdSpace.s3),
            ChunkyButton(key: OpeningScreen.openKey, label: t.openGate, onPressed: _open),
            if (nickname.isNotEmpty) ..._others(context),
          ],
          _Ask.open => [
            if (nickname.isNotEmpty) ...[
              Text(t.openingWelcome(nickname), style: md.text.title, textAlign: TextAlign.center),
              const SizedBox(height: MdSpace.s4),
            ],
            ChunkyButton(key: OpeningScreen.openKey, label: t.openGate, onPressed: _open),
            // Another child on the same phone, before the gate opens.
            if (nickname.isNotEmpty) ..._others(context),
          ],
        },
      ),
    );
  }

  List<Widget> _others(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final progress = widget.progress;
    final others = progress.profiles.where((p) => p.id != progress.active.id && p.nickname.isNotEmpty);
    return [
      const SizedBox(height: MdSpace.s3),
      if (others.isNotEmpty) Text(t.gateWho, style: md.text.caption, textAlign: TextAlign.center),
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: MdSpace.s2,
        children: [
          for (final p in others)
            TextButton.icon(
              onPressed: () => setState(() => progress.switchTo(p.id)),
              icon: ProfileAvatar(index: p.avatar, size: MdSize.iconLg, semanticsLabel: t.avatarName('${p.avatar}')),
              label: Text(p.nickname),
            ),
          if (progress.canAddProfile) TextButton(key: OpeningScreen.otherKey, onPressed: _someoneElse, child: Text(t.gateSomeoneElse)),
        ],
      ),
    ];
  }
}

/// The card comes up from the ground once.
class _Rise extends StatelessWidget {
  const _Rise({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: MdMotion.of(context, MdMotion.standard),
    curve: MdMotion.enter,
    builder: (context, v, child) => Opacity(
      opacity: v,
      child: Transform.translate(offset: Offset(0, 40 * (1 - v)), child: child),
    ),
    child: child,
  );
}
