// A child's picture in the parent area (design system: ProfileAvatar). Shapes
// from nature and the book, never faces, people or mascots (tracker G-16).
import 'package:material_ui/material_ui.dart';

import '../../progress/progress_store.dart' show avatarCount;
import '../md_theme.dart';
import '../tokens.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.index, required this.semanticsLabel, this.size = MdSize.tapParent});

  final int index;
  final String semanticsLabel;
  final double size;

  static Key choiceKey(int i) => Key('avatar-choice-$i');

  static const icons = [
    Icons.star_rounded,
    Icons.nightlight_round,
    Icons.eco_rounded,
    Icons.water_drop_rounded,
    Icons.wb_sunny_rounded,
    Icons.menu_book_rounded,
    Icons.local_florist_rounded,
    Icons.landscape_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    assert(icons.length == avatarCount);
    final c = MdTheme.of(context).colors;
    final (fill, ink) = switch (index % 4) {
      0 => (c.goldSoft, c.goldInk),
      1 => (c.skySoft, c.skyStrong),
      2 => (c.brandSoft, c.brandStrong),
      _ => (c.coralSoft, c.coralInk),
    };
    return Semantics(
      image: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
        child: Icon(icons[index.clamp(0, icons.length - 1)], color: ink, size: size * .55),
      ),
    );
  }
}
