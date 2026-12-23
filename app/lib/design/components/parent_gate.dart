// The gate in front of every grown-up screen (design system: ParentGate), as the
// Apple Kids Category and Google Families rules require. Hold the key for 3
// seconds while a ring fills, then answer a sum written in words with a number
// pad, so a pre-reader cannot solve it by matching digits. A wrong answer goes
// back to the hold, so guessing is slow. Keeping the gate open
// for 5 minutes is the screen's job (tracker P1-10).
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../icons.dart';

import '../../l10n/app_localizations.dart';
import '../locales.dart';
import '../md_theme.dart';
import '../tokens.dart';

class ParentGate extends StatefulWidget {
  const ParentGate({super.key, required this.onPassed, this.random});

  final VoidCallback onPassed;

  /// Picks the sums. Tests pass a seeded one.
  final Random? random;

  static const holdTime = Duration(seconds: 3);
  static const keyButton = Key('gate-key');
  static const padKey = Key('gate-pad');
  static Key digitKey(int d) => Key('gate-digit-$d');

  @override
  State<ParentGate> createState() => ParentGateState();
}

class ParentGateState extends State<ParentGate> with SingleTickerProviderStateMixin {
  // The hold always takes 3 seconds, even under reduced motion: it is a lock, not decoration.
  late final AnimationController _hold = AnimationController(vsync: this, duration: ParentGate.holdTime)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) setState(_newQuestion);
    });
  late final Random _random = widget.random ?? Random();

  (int, int)? _question;
  String _answer = '';

  /// The current sum, once the key has been held. Visible for tests.
  (int, int)? get question => _question;
  String get answer => _answer;

  void _newQuestion() {
    _question = (2 + _random.nextInt(8), 2 + _random.nextInt(8));
    _answer = '';
  }

  void _digit(int d) {
    if (_answer.length < 2) setState(() => _answer += '$d');
  }

  void _submit() {
    final (a, b) = _question!;
    if (int.tryParse(_answer) == a + b) {
      widget.onPassed();
    } else {
      // Back to the key: every guess costs another 3-second hold (tracker C-17).
      setState(() {
        _question = null;
        _answer = '';
        _hold.reset();
      });
    }
  }

  KeyEventResult _holdKey(FocusNode node, KeyEvent e) {
    if (e.logicalKey != LogicalKeyboardKey.space && e.logicalKey != LogicalKeyboardKey.enter) return KeyEventResult.ignored;
    if (e is KeyDownEvent) _hold.forward(from: 0);
    if (e is KeyUpEvent && !_hold.isCompleted) _hold.reset();
    return KeyEventResult.handled;
  }

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    final c = md.colors;
    final t = L10n.of(context);
    final q = _question;
    return Container(
      width: 320,
      padding: const EdgeInsetsDirectional.all(MdSpace.s5),
      decoration: BoxDecoration(color: c.surfaceRaised, borderRadius: MdRadius.rXl, boxShadow: MdShadow.card(Theme.of(context).brightness)),
      child: q == null
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(t.parentGateHint, style: md.text.body, textAlign: TextAlign.center),
                const SizedBox(height: MdSpace.s4),
                // A finger holds it; a keyboard holds Space or Enter for the same
                // 3 seconds; switch access and screen readers use their own long
                // press. The sum that follows is the real lock in every case.
                Focus(
                  onKeyEvent: _holdKey,
                  child: Listener(
                    key: ParentGate.keyButton,
                    onPointerDown: (_) => _hold.forward(from: 0),
                    onPointerUp: (_) => _hold.isCompleted ? null : _hold.reset(),
                    onPointerCancel: (_) => _hold.isCompleted ? null : _hold.reset(),
                    child: Semantics(
                      button: true,
                      label: t.parentGateHint,
                      onLongPress: () => _hold.value = 1,
                      excludeSemantics: true,
                      child: AnimatedBuilder(
                        animation: _hold,
                        builder: (context, _) => CustomPaint(
                          size: const Size.square(120),
                          painter: _Ring(_hold.value, track: c.surfaceSunken, fill: c.brand),
                          child: SizedBox.square(
                            dimension: 120,
                            child: Icon(MdIcons.key, size: MdSize.iconLg, color: c.ink),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )
          : KeyedSubtree(
              key: ParentGate.padKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(t.gateQuestion(t.numberWord('${q.$1}'), t.numberWord('${q.$2}')), style: md.text.body, textAlign: TextAlign.center),
                  const SizedBox(height: MdSpace.s3),
                  Container(
                    height: MdSize.tapParent,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: c.surfaceSunken, borderRadius: MdRadius.rMd),
                    child: Text(mdDigits(_answer, md.locale), style: md.text.number.copyWith(fontSize: md.text.title.fontSize)),
                  ),
                  const SizedBox(height: MdSpace.s3),
                  // Phone number pads read 1 2 3 left to right in every language.
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Column(
                      children: [
                        for (final row in const [
                          [1, 2, 3],
                          [4, 5, 6],
                          [7, 8, 9],
                        ])
                          Row(children: [for (final d in row) _key(md, d)]),
                        Row(
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsetsDirectional.all(MdSpace.s1),
                                child: OutlinedButton(
                                  onPressed: () =>
                                      setState(() => _answer = _answer.isEmpty ? '' : _answer.substring(0, _answer.length - 1)),
                                  child: Icon(MdIcons.backspace, semanticLabel: t.actionDelete, size: MdSize.iconSm),
                                ),
                              ),
                            ),
                            _key(md, 0),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsetsDirectional.all(MdSpace.s1),
                                child: FilledButton(onPressed: _answer.isEmpty ? null : _submit, child: Text(t.actionOk)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _key(MdTheme md, int d) => Expanded(
    child: Padding(
      padding: const EdgeInsetsDirectional.all(MdSpace.s1),
      child: OutlinedButton(key: ParentGate.digitKey(d), onPressed: () => _digit(d), child: Text(mdDigits(d, md.locale))),
    ),
  );
}

class _Ring extends CustomPainter {
  _Ring(this.progress, {required this.track, required this.fill});
  final double progress;
  final Color track, fill;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: size.width / 2 - 6);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * pi, false, p..color = track);
    if (progress > 0) canvas.drawArc(rect, -pi / 2, 2 * pi * progress, false, p..color = fill);
  }

  @override
  bool shouldRepaint(_Ring old) => old.progress != progress || old.track != track || old.fill != fill;
}
