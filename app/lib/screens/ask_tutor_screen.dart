// "Ask the tutor": a grown-up asks how to teach the child, and gets the book's own
// words with the page (Hg, 2026-12-23: the live AI is for ages 18 and over). Always
// behind the parent gate. The ready questions work with no internet.
import 'package:material_ui/material_ui.dart';

import '../design/components/round_buttons.dart';
import '../design/icons.dart';
import '../design/locales.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../tutor/tutor_answers.dart';

/// One question and what came back. Null [reply] while waiting.
class _Turn {
  _Turn(this.question, [this.reply]);
  final String question;
  Object? reply; // a TutorAnswer, or a _Note
}

enum _Note { outside, unclear, away }

class AskTutorScreen extends StatefulWidget {
  const AskTutorScreen({super.key, this.answers, AskTutor? ask, this.test = tutorTest})
    : ask =
          ask ??
          (test
              ? askTestTutorServer
              : tutorUrl == ''
              ? null
              : askTutorServer);

  /// Loaded from the app when null.
  final TutorAnswers? answers;

  /// Null when the app was built without a tutor server: then only the ready
  /// questions are offered.
  final AskTutor? ask;

  /// A test build: the server's address can be typed here.
  final bool test;

  static const addressKey = Key('ask-tutor-address');
  static const fieldKey = Key('ask-tutor-field');
  static const sendKey = Key('ask-tutor-send');
  static const maxLength = 200;

  @override
  State<AskTutorScreen> createState() => _AskTutorScreenState();
}

class _AskTutorScreenState extends State<AskTutorScreen> {
  late TutorAnswers? _answers = widget.answers;
  final _field = TextEditingController();
  final _scroll = ScrollController();
  final _turns = <_Turn>[];
  bool _waiting = false;

  @override
  void initState() {
    super.initState();
    if (_answers == null) {
      TutorAnswers.load().then((a) {
        if (mounted) setState(() => _answers = a);
      });
    }
  }

  @override
  void dispose() {
    _field.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _show(_Turn turn) {
    setState(() => _turns.add(turn));
    _toEnd();
  }

  void _toEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted || !_scroll.hasClients) return;
    final end = _scroll.position.maxScrollExtent;
    if (MdMotion.reduced(context)) return _scroll.jumpTo(end);
    _scroll.animateTo(end, duration: MdMotion.standard, curve: MdMotion.enter);
  });

  Future<void> _send() async {
    final question = _field.text.trim();
    final answers = _answers;
    final ask = widget.ask;
    if (question.isEmpty || _waiting || answers == null || ask == null) return;
    _field.clear();
    final turn = _Turn(question);
    _waiting = true;
    _show(turn);
    Object reply;
    try {
      reply = switch (await ask(question)) {
        'outside' => _Note.outside,
        final id => answers[id] ?? _Note.unclear,
      };
    } on TutorAway {
      reply = _Note.away;
    }
    if (!mounted) return;
    setState(() {
      turn.reply = reply;
      _waiting = false;
    });
    _toEnd();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(MdSpace.s4, MdSpace.s3, MdSpace.s4, MdSpace.s2),
                  child: Row(
                    children: [
                      MdCloseButton(label: t.actionClose, onTap: () => Navigator.of(context).pop()),
                      const SizedBox(width: MdSpace.s2),
                      Expanded(child: Text(t.askTutor, style: md.text.title)),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: _scroll,
                    padding: const EdgeInsetsDirectional.all(MdSpace.s4),
                    children: [
                      Text(t.askTutorNote, style: md.text.body),
                      if (widget.test) ...[
                        const SizedBox(height: MdSpace.s4),
                        TextFormField(
                          key: AskTutorScreen.addressKey,
                          initialValue: testTutorUrl,
                          onChanged: (v) => testTutorUrl = v,
                          keyboardType: TextInputType.url,
                          textDirection: TextDirection.ltr,
                          autocorrect: false,
                          decoration: const InputDecoration(hintText: 'https://tutor.example.com'),
                        ),
                      ],
                      const SizedBox(height: MdSpace.s4),
                      Wrap(
                        spacing: MdSpace.s2,
                        runSpacing: MdSpace.s2,
                        children: [
                          for (final a in _answers?.suggested ?? const <TutorAnswer>[])
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: MdSpace.s4, vertical: MdSpace.s2),
                              ),
                              onPressed: _waiting ? null : () => _show(_Turn(a.question(language), a)),
                              child: Text(a.question(language), textAlign: TextAlign.center),
                            ),
                        ],
                      ),
                      for (final turn in _turns) ...[
                        const SizedBox(height: MdSpace.s5),
                        _Question(turn.question),
                        const SizedBox(height: MdSpace.s2),
                        Semantics(liveRegion: turn == _turns.last, child: _Reply(turn.reply)),
                      ],
                    ],
                  ),
                ),
                if (widget.ask != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(MdSpace.s4, MdSpace.s2, MdSpace.s4, MdSpace.s3),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                key: AskTutorScreen.fieldKey,
                                controller: _field,
                                maxLength: AskTutorScreen.maxLength,
                                minLines: 1,
                                maxLines: 3,
                                textInputAction: TextInputAction.send,
                                onSubmitted: (_) => _send(),
                                decoration: InputDecoration(hintText: t.askTutorHint, counterText: ''),
                              ),
                            ),
                            const SizedBox(width: MdSpace.s2),
                            IconButton.filled(
                              key: AskTutorScreen.sendKey,
                              tooltip: t.actionSend,
                              constraints: const BoxConstraints(
                                minWidth: MdSize.tapParent,
                                minHeight: MdSize.tapParent,
                              ),
                              onPressed: _waiting ? null : _send,
                              icon: const Icon(MdIcons.arrowForward),
                            ),
                          ],
                        ),
                        const SizedBox(height: MdSpace.s2),
                        Text(t.askTutorPrivacy, style: md.text.caption.copyWith(color: md.colors.inkMuted)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Question extends StatelessWidget {
  const _Question(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s4, vertical: MdSpace.s3),
        decoration: BoxDecoration(color: md.colors.surfaceSunken, borderRadius: MdRadius.rLg),
        child: Text(text, style: md.text.body),
      ),
    );
  }
}

class _Reply extends StatelessWidget {
  const _Reply(this.reply);
  final Object? reply;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final reply = this.reply;
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(MdSpace.s4),
        child: switch (reply) {
          TutorAnswer() => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!arabic) ...[Text(reply.english, style: md.text.body), const SizedBox(height: MdSpace.s3)],
              // The author's words, always in Arabic.
              if (arabic || reply.page != null)
                Text(
                  reply.arabic,
                  textDirection: TextDirection.rtl,
                  style: md.text.body.copyWith(fontFamily: MdFonts.cairo, height: 1.9),
                ),
              if (reply.page case final page?) ...[
                const SizedBox(height: MdSpace.s3),
                Text(
                  t.askTutorPage(mdDigits(page, md.locale)),
                  style: md.text.caption.copyWith(color: md.colors.brandStrong),
                ),
              ],
            ],
          ),
          _Note.outside => Text(t.askTutorOutside, style: md.text.body),
          _Note.unclear => Text(t.askTutorUnclear, style: md.text.body),
          _Note.away => Text(t.askTutorAway, style: md.text.body),
          _ => Text(t.askTutorWaiting, style: md.text.body.copyWith(color: md.colors.inkMuted)),
        },
      ),
    );
  }
}
