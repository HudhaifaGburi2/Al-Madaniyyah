// Trace it: the child draws the letter with a finger over a dotted guide, then
// taps its dots (design system: TracePad). Strokes keep real Arabic writing order
// in every UI language; page coordinates never mirror.
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../content/strokes.dart';
import '../../lesson/tracing.dart';
import '../md_theme.dart';
import '../tokens.dart';

class TracePad extends StatefulWidget {
  const TracePad({super.key, required this.letter, required this.semanticsLabel, required this.onComplete, this.onMiss});

  final LetterStrokes letter;
  final String semanticsLabel;
  final VoidCallback onComplete;

  /// A stroke that did not follow the letter.
  final VoidCallback? onMiss;

  @override
  State<TracePad> createState() => _TracePadState();
}

class _TracePadState extends State<TracePad> with TickerProviderStateMixin {
  TraceSession? _session;
  final List<List<Offset>> _inked = [];
  List<Offset> _line = [];
  late final AnimationController _hint = AnimationController(vsync: this, duration: MdMotion.celebrate * 2);

  /// The start dot of a waiting stroke pulses a few times, then rests, so the
  /// child sees where to begin; once the strokes are done, the dots still to tap
  /// pulse the same way. Never under reduced motion (TracePad README).
  late final AnimationController _start = AnimationController(vsync: this, duration: MdMotion.celebrate);
  static const _startPulses = 3;
  bool _firstPulse = true;

  void _pulseStart() {
    if (MdMotion.reduced(context)) return;
    // The last frame lands a little past the end of the last cycle: rest at 0.
    // (A new pulse or dispose cancels this one, and then this never runs.)
    _start.repeat(reverse: true, count: _startPulses * 2).whenComplete(() {
      if (mounted) _start.value = 0;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_firstPulse) {
      _firstPulse = false;
      _pulseStart();
    }
  }

  @override
  void dispose() {
    _hint.dispose();
    _start.dispose();
    super.dispose();
  }

  TraceSession _sessionFor(double side) {
    final s = _session;
    if (s != null && s.side == side) return s;
    _inked.clear();
    return _session = TraceSession(letter: widget.letter, side: side);
  }

  void _end(TraceSession s) {
    final line = _line;
    var missed = false;
    setState(() {
      _line = [];
      if (s.trace(line)) {
        _inked.add(line);
        _hint.reset();
        if (!s.complete) _pulseStart(); // the next stroke's start, or the dots to tap
      } else {
        missed = !s.tracingDone;
        if (s.showHint && !MdMotion.reduced(context)) _hint.forward(from: 0); // runs once per missed try, never loops
      }
    });
    if (missed) widget.onMiss?.call();
    _maybeDone(s);
  }

  void _tap(TraceSession s, Offset p) {
    if (s.tapDot(p)) {
      setState(() {});
    } else if (!s.complete) {
      // A tap that finds no dot counts like a missed stroke, so a child who does
      // not see the dot still reaches Continue (C-31).
      widget.onMiss?.call();
    }
    _maybeDone(s);
  }

  Offset? _dragFrom;
  bool _reported = false;
  void _maybeDone(TraceSession s) {
    if (s.complete && !_reported) {
      _reported = true;
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        // 280 on a phone, 400 on a tablet, never wider than the room given nor taller
        // than half the screen, so in landscape the whole pad and its title fit.
        final side = (constraints.maxWidth >= 480 ? 400.0 : 280.0)
            .clamp(0.0, constraints.maxWidth)
            .clamp(0.0, MediaQuery.sizeOf(context).height / 2);
        final s = _sessionFor(side);
        return Semantics(
          label: widget.semanticsLabel,
          child: SizedBox.square(
            dimension: side,
            child: DecoratedBox(
              decoration: BoxDecoration(color: md.colors.surfaceSunken, borderRadius: MdRadius.rLg),
              child: RawGestureDetector(
                behavior: HitTestBehavior.opaque,
                gestures: {
                  // While tracing, the pad takes the finger at once, so a page that
                  // scrolls around it can never steal the stroke.
                  if (!s.tracingDone)
                    _EagerPan: GestureRecognizerFactoryWithHandlers<_EagerPan>(
                      () => _EagerPan(debugOwner: this),
                      (r) => r
                        ..onStart = ((d) => setState(() => _line = [d.localPosition]))
                        ..onUpdate = ((d) => setState(() => _line = [..._line, d.localPosition]))
                        ..onEnd = ((_) => _end(s)),
                    ),
                  // Dots are tapped once the strokes are done.
                  if (s.tracingDone)
                    TapGestureRecognizer: GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                      () => TapGestureRecognizer(debugOwner: this),
                      (r) => r.onTapUp = (d) => _tap(s, d.localPosition),
                    ),
                  // A small drag on a dot is still a tap on it; anywhere else it is a miss.
                  if (s.tracingDone)
                    PanGestureRecognizer: GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
                      () => PanGestureRecognizer(debugOwner: this),
                      (r) => r
                        ..onStart = ((d) => _dragFrom = d.localPosition)
                        ..onEnd = ((_) {
                          final from = _dragFrom;
                          _dragFrom = null;
                          if (from != null) _tap(s, from);
                        }),
                    ),
                },
                child: AnimatedBuilder(
                  animation: Listenable.merge([_hint, _start]),
                  builder: (context, _) => CustomPaint(
                    size: Size.square(side),
                    painter: _TracePainter(
                      session: s,
                      inked: _inked,
                      line: _line,
                      colors: md.colors,
                      hint: s.showHint ? (MdMotion.reduced(context) ? 1 : _hint.value) : null,
                      startPulse: _start.value,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TracePainter extends CustomPainter {
  _TracePainter({
    required this.session,
    required this.inked,
    required this.line,
    required this.colors,
    required this.hint,
    this.startPulse = 0,
  });

  final TraceSession session;
  final List<List<Offset>> inked;
  final List<Offset> line;
  final MdColorTokens colors;

  /// Progress of the hint along the current stroke (0 to 1), or null when hidden.
  final double? hint;

  /// 0 at rest, 1 at the widest point of the pulse: the waiting stroke's start
  /// dot, or the dots still to tap once the strokes are done.
  final double startPulse;

  Path _path(List<Offset> pts) {
    final p = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final o in pts.skip(1)) {
      p.lineTo(o.dx, o.dy);
    }
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final strokes = session.strokes;
    final guideDot = Paint()..color = colors.lineStrong;
    // Where a line goes back over itself, one row of dots is enough.
    final drawn = <Offset>[];
    for (final s in strokes) {
      for (final metric in _path(s).computeMetrics()) {
        for (var d = 0.0; d <= metric.length; d += 24) {
          final at = metric.getTangentForOffset(d)!.position;
          if (drawn.any((o) => (o - at).distance < 15)) continue;
          drawn.add(at);
          canvas.drawCircle(at, 7, guideDot);
        }
      }
    }

    final ink = Paint()
      ..color = colors.brand
      ..strokeWidth = 22
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final l in [...inked, line]) {
      if (l.length > 1) canvas.drawPath(_path(l), ink);
      if (l.length == 1) canvas.drawCircle(l.single, 11, ink..style = PaintingStyle.fill);
      ink.style = PaintingStyle.stroke;
    }

    if (!session.tracingDone) {
      final current = strokes[session.strokeIndex];
      canvas.drawCircle(current.first, 14 + 5 * startPulse, Paint()..color = colors.sky);
      final h = hint;
      if (h != null) {
        final metric = _path(current).computeMetrics().first;
        canvas.drawCircle(metric.getTangentForOffset(metric.length * h)!.position, 12, Paint()..color = colors.sky);
      }
    }

    final dots = session.dots;
    for (var i = 0; i < dots.length; i++) {
      final tapped = session.isDotTapped(i);
      final waiting = session.tracingDone && !tapped;
      canvas.drawCircle(
        dots[i],
        10 + (waiting ? 4 * startPulse : 0),
        Paint()..color = tapped ? colors.brand : (session.tracingDone ? colors.ink : colors.lineStrong),
      );
    }
  }

  @override
  bool shouldRepaint(_TracePainter old) => true;
}

/// A pan that wins the gesture arena as soon as the finger lands on the pad.
class _EagerPan extends PanGestureRecognizer {
  _EagerPan({super.debugOwner});

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}
