// The light wind in the palm grove. One slow clock moves every palm on the screen,
// so they sway together. This is the one looping decoration in the app, asked for by
// Hg (2026-12-23) over the design system's "no looping decoration": it stops when the
// phone asks for less motion, and nothing else in the app loops.
import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

class Breeze extends StatefulWidget {
  const Breeze({super.key, required this.child});
  final Widget child;

  /// Tests that wait for the screen to settle switch the wind off.
  static bool enabled = true;

  /// One whole sway pattern; it ends where it began, so the loop has no jump.
  static const cycle = Duration(seconds: 12);

  static Animation<double> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BreezeScope>()?.time ?? const AlwaysStoppedAnimation(0);

  @override
  State<Breeze> createState() => _BreezeState();
}

class _BreezeState extends State<Breeze> with SingleTickerProviderStateMixin {
  late final AnimationController _time = AnimationController(vsync: this, duration: Breeze.cycle);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final blow = Breeze.enabled && !MdMotion.reduced(context);
    if (blow && !_time.isAnimating) _time.repeat();
    if (!blow && _time.isAnimating) _time.stop();
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _BreezeScope(time: _time, child: widget.child);
}

class _BreezeScope extends InheritedWidget {
  const _BreezeScope({required this.time, required super.child});
  final Animation<double> time;

  @override
  bool updateShouldNotify(_BreezeScope old) => old.time != time;
}
