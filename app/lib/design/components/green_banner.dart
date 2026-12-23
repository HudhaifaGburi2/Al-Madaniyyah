// The green banner at the top of a bab and of a lesson: the brand gradient under the
// faint ring pattern (نمط الحلقات, MOBILE_DESIGN_SYSTEM.md section 8).
import 'package:material_ui/material_ui.dart';

import '../md_theme.dart';
import '../tokens.dart';
import 'round_buttons.dart';

class GreenBanner extends StatelessWidget {
  const GreenBanner({
    super.key,
    required this.overline,
    required this.titleAr,
    required this.closeLabel,
    required this.onClose,
    this.trailing,
  });

  /// A short line above the title.
  final String overline;

  /// The book's own title: Arabic in every UI language.
  final String titleAr;
  final String closeLabel;
  final VoidCallback onClose;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    final c = md.colors;
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: MdGradient.green),
      child: CustomPaint(
        painter: _RingsPainter(c.onBrand.withValues(alpha: .07)),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(MdSpace.s3, MdSpace.s3, MdSpace.s3, MdSpace.s5),
            child: Row(
              children: [
                MdCloseButton(label: closeLabel, onTap: onClose),
                const SizedBox(width: MdSpace.s2),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        overline,
                        style: md.text.label.copyWith(color: c.onBrand),
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        titleAr,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                        style: md.text.title.copyWith(fontFamily: MdFonts.cairo, color: c.onBrand),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: MdSpace.s2),
                trailing ?? const SizedBox(width: MdSize.tapKid),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The same green top for a page with nothing to go back to.
class GreenTitle extends StatelessWidget {
  const GreenTitle({super.key, required this.overline, required this.title});
  final String overline, title;

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    final c = md.colors;
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: MdGradient.green),
      child: CustomPaint(
        painter: _RingsPainter(c.onBrand.withValues(alpha: .07)),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(MdSpace.s5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  overline,
                  style: md.text.label.copyWith(color: c.onBrand),
                  textAlign: TextAlign.center,
                ),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: md.text.title.copyWith(color: c.onBrand),
                    textAlign: TextAlign.center,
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

class _RingsPainter extends CustomPainter {
  const _RingsPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.clipRect(Offset.zero & size);
    for (var y = 0.0; y <= size.height + 60; y += 60) {
      for (var x = 0.0; x <= size.width + 60; x += 60) {
        canvas.drawCircle(Offset(x, y), 60, ring);
      }
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) => old.color != color;
}

/// How far a lesson or bab has come: 6 high, a pill, filling from the reading side.
class MdProgressBar extends StatelessWidget {
  const MdProgressBar({super.key, required this.value});
  final double value;

  @override
  Widget build(BuildContext context) {
    final c = MdTheme.of(context).colors;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(MdRadius.pill),
        child: LinearProgressIndicator(value: value, minHeight: 6, color: c.brand, backgroundColor: c.line),
      ),
    );
  }
}
