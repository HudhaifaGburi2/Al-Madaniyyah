// The top bar of a level: a close button at the start edge and a pill bar of the
// steps done. No numbers, no timer, no lives (design system: LessonProgress).
import 'package:material_ui/material_ui.dart';

import '../md_theme.dart';
import '../tokens.dart';

class LessonProgress extends StatelessWidget {
  const LessonProgress({super.key, required this.done, required this.total, required this.closeLabel, required this.onClose});

  final int done, total;
  final String closeLabel;
  final VoidCallback onClose;

  static const trackKey = Key('lesson-progress-track');
  static const fillKey = Key('lesson-progress-fill');

  @override
  Widget build(BuildContext context) {
    final c = MdTheme.of(context).colors;
    final fraction = total <= 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    return Row(
      children: [
        Semantics(
          button: true,
          label: closeLabel,
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onClose,
            child: SizedBox.square(
              dimension: MdSize.tapKid,
              child: Center(
                child: Container(
                  width: MdSize.tapParent,
                  height: MdSize.tapParent,
                  decoration: BoxDecoration(
                    color: c.surfaceRaised,
                    shape: BoxShape.circle,
                    border: Border.all(color: c.lineStrong, width: 2),
                  ),
                  child: Icon(Icons.close_rounded, size: MdSize.iconSm, color: c.ink),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: MdSpace.s3),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(MdRadius.pill),
            child: Container(
              key: trackKey,
              height: 16,
              color: c.surfaceSunken,
              alignment: AlignmentDirectional.centerStart,
              child: AnimatedFractionallySizedBox(
                duration: MdMotion.of(context, MdMotion.quick),
                curve: MdMotion.enter,
                widthFactor: fraction,
                heightFactor: 1,
                child: DecoratedBox(
                  key: fillKey,
                  decoration: BoxDecoration(color: c.brand, borderRadius: BorderRadius.circular(MdRadius.pill)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
