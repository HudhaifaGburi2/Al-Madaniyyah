// The focus ring (design system README, Accessibility): a 3px solid `focus`
// outline 4px outside the focused control. It is drawn once, over the whole
// app, around whatever holds the keyboard or switch focus, so every control,
// ours and Material's, gets the same ring. A finger never shows it: it appears
// only in Flutter's keyboard highlight mode.
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'md_theme.dart';
import 'tokens.dart';

class MdFocusRingLayer extends StatefulWidget {
  const MdFocusRingLayer({super.key, required this.child});
  final Widget child;

  static const paintKey = Key('md-focus-ring');
  static const gap = 4.0, width = 3.0;

  @override
  State<MdFocusRingLayer> createState() => _MdFocusRingLayerState();
}

class _MdFocusRingLayerState extends State<MdFocusRingLayer> {
  Rect? _around;
  bool _watching = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_changed);
    FocusManager.instance.addHighlightModeListener(_modeChanged);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_changed);
    FocusManager.instance.removeHighlightModeListener(_modeChanged);
    super.dispose();
  }

  void _modeChanged(FocusHighlightMode _) => _changed();

  /// The focus moved: measure after the next frame.
  void _changed() {
    _watch();
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  /// Measures after a frame. While a ring is shown it measures again after
  /// each later frame, so it follows a control that scrolls or moves, without
  /// asking for frames of its own.
  void _watch() {
    if (_watching) return;
    _watching = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _watching = false;
      if (!mounted) return;
      final around = _measure();
      if (around != _around) setState(() => _around = around);
      if (around != null) _watch();
    });
  }

  Rect? _measure() {
    final manager = FocusManager.instance;
    if (manager.highlightMode != FocusHighlightMode.traditional) return null;
    final node = manager.primaryFocus;
    if (node == null || node is FocusScopeNode) return null;
    final box = node.context?.findRenderObject();
    final layer = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize || layer is! RenderBox) return null;
    return box.localToGlobal(Offset.zero, ancestor: layer) & box.size;
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    key: MdFocusRingLayer.paintKey,
    foregroundPainter: MdFocusRingPainter(
      around: _around,
      gap: MdFocusRingLayer.gap,
      width: MdFocusRingLayer.width,
      color: MdTheme.of(context).colors.focus,
    ),
    child: widget.child,
  );
}

class MdFocusRingPainter extends CustomPainter {
  MdFocusRingPainter({this.around, required this.gap, required this.width, required this.color});

  /// The focused control, or null when no ring is shown.
  final Rect? around;
  final double gap, width;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = around;
    if (r == null) return;
    // The stroke's inner edge sits [gap] outside the control.
    final ring = r.inflate(gap + width / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(ring, const Radius.circular(MdRadius.md + MdFocusRingLayer.gap)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(MdFocusRingPainter old) => old.around != around || old.color != color || old.gap != gap || old.width != width;
}
