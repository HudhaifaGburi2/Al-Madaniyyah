// One level on the lesson path map (design system: MapNode).
import 'package:material_ui/material_ui.dart';

import '../locales.dart';
import '../md_theme.dart';
import '../tokens.dart';

enum MapNodeState { done, current, open, locked }

class MapNode extends StatelessWidget {
  const MapNode({super.key, required this.index, required this.state, required this.semanticsLabel, required this.onTap, this.stars = 0});

  /// Shown in the locale's digits.
  final int index;
  final MapNodeState state;

  /// 0 to 3, shown under done nodes only.
  final int stars;
  final String semanticsLabel;

  /// Called for locked nodes too, so the screen can say "Finish the glowing one first".
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    final c = md.colors;
    final brightness = Theme.of(context).brightness;
    final number = Text(mdDigits(index, md.locale), style: md.text.number.copyWith(fontSize: md.text.title.fontSize, height: 1));

    final (BoxDecoration deco, Widget face) = switch (state) {
      MapNodeState.current => (
        BoxDecoration(
          color: c.brand,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: c.brandStrong, offset: const Offset(0, MdSize.pressDepth)),
            ...MdShadow.glow(brightness),
          ],
        ),
        Icon(Icons.play_arrow_rounded, size: 40, color: c.onBrand),
      ),
      MapNodeState.done => (
        BoxDecoration(
          color: c.brandSoft,
          shape: BoxShape.circle,
          border: Border.all(color: c.brand, width: 3),
        ),
        DefaultTextStyle.merge(
          style: TextStyle(color: c.brandStrong),
          child: number,
        ),
      ),
      MapNodeState.open => (
        BoxDecoration(
          color: c.surfaceRaised,
          shape: BoxShape.circle,
          border: Border.all(color: c.lineStrong, width: 3),
        ),
        DefaultTextStyle.merge(
          style: TextStyle(color: c.ink),
          child: number,
        ),
      ),
      MapNodeState.locked => (
        BoxDecoration(color: c.locked, shape: BoxShape.circle),
        Icon(Icons.lock_rounded, size: 36, color: c.lockedInk),
      ),
    };

    return Semantics(
      button: true,
      enabled: state != MapNodeState.locked,
      label: semanticsLabel,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: MdSize.mapNode, height: MdSize.mapNode, alignment: Alignment.center, decoration: deco, child: face),
            if (state == MapNodeState.done) ...[
              const SizedBox(height: MdSpace.s1),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < 3; i++)
                    Icon(i < stars ? Icons.star_rounded : Icons.star_outline_rounded, size: 20, color: i < stars ? c.gold : c.lineStrong),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
