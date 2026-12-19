// BookPage: the real printed page from the book, where the child taps any item to
// hear it and pinches to zoom. Added to the design system for Hg's decision that
// children can see the pages as well as play levels (tracker D-07).
// Page coordinates never mirror: the book looks the same in every UI language.
import 'package:material_ui/material_ui.dart';

import '../../content/model.dart';
import '../md_theme.dart';
import '../tokens.dart';
import 'md_components.dart';

class BookPageView extends StatefulWidget {
  const BookPageView({super.key, required this.page, required this.onItemTap, this.image, this.onZoomChanged});

  final BookPage page;

  /// The page artwork exported from InDesign. Without it the page's items are
  /// shown as text in book order, so the screen still works before the import.
  final ImageProvider? image;
  final ValueChanged<Item> onItemTap;

  /// Told when the child zooms in or back out, so the page screen can stop
  /// turning pages while a zoomed page is being moved around.
  final ValueChanged<bool>? onZoomChanged;

  static const missingImageKey = Key('book-page-missing-image');

  /// Shape of a page whose size is unknown (A4).
  static const fallbackAspect = 1 / 1.4142;

  @override
  State<BookPageView> createState() => _BookPageViewState();
}

class _BookPageViewState extends State<BookPageView> {
  String? _reading; // the last item tapped keeps a gold-soft backdrop
  final _zoom = TransformationController();
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _zoom.addListener(() {
      final zoomed = _zoom.value.entry(0, 0) > 1.01;
      if (zoomed != _zoomed) {
        _zoomed = zoomed;
        widget.onZoomChanged?.call(zoomed);
      }
    });
  }

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  void _tap(Item item) {
    setState(() => _reading = item.id);
    widget.onItemTap(item);
  }

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    final c = md.colors;
    final locale = Localizations.localeOf(context);
    final card = BoxDecoration(color: c.surfaceRaised, borderRadius: MdRadius.rMd, boxShadow: MdShadow.card(Theme.of(context).brightness));
    final image = widget.image;

    if (image == null) {
      return DecoratedBox(
        decoration: card,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(MdSpace.s5),
          child: Directionality(
            textDirection: TextDirection.rtl, // book order, whatever the UI language
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: MdSpace.s4,
              runSpacing: MdSpace.s3,
              children: [
                for (final item in widget.page.items)
                  _Spot(
                    label: item.nameFor(locale),
                    reading: _reading == item.id,
                    onTap: () => _tap(item),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: MdSize.tapKid, minHeight: MdSize.tapKid),
                      child: Center(widthFactor: 1, heightFactor: 1, child: QaidaText(item.text, size: QaidaSize.md)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    final size = widget.page.size;
    return AspectRatio(
      aspectRatio: size == null ? BookPageView.fallbackAspect : size.width / size.height,
      child: DecoratedBox(
        decoration: card,
        child: ClipRRect(
          borderRadius: MdRadius.rMd,
          child: InteractiveViewer(
            transformationController: _zoom,
            maxScale: 4,
            child: LayoutBuilder(
              builder: (context, box) => Stack(
                fit: StackFit.expand,
                children: [
                  Image(
                    image: image,
                    fit: BoxFit.fill,
                    excludeFromSemantics: true,
                    // A missing picture still shows a page, and its items can still be tapped.
                    errorBuilder: (context, error, stack) =>
                        ColoredBox(key: BookPageView.missingImageKey, color: MdTheme.of(context).colors.surfaceSunken),
                  ),
                  for (final item in widget.page.items)
                    if (item.box case final b?)
                      Positioned.fromRect(
                        rect: Rect.fromLTWH(b.left * box.maxWidth, b.top * box.maxHeight, b.width * box.maxWidth, b.height * box.maxHeight),
                        child: _Spot(label: item.nameFor(locale), reading: _reading == item.id, onTap: () => _tap(item)),
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One tappable item on the page. The item being read gets a gold-soft rounded
/// backdrop; the glyph itself never changes colour (harakat are hard to see in colour).
class _Spot extends StatelessWidget {
  const _Spot({required this.label, required this.reading, required this.onTap, this.child});
  final String label;
  final bool reading;
  final VoidCallback onTap;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = MdTheme.of(context).colors;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: MdMotion.of(context, MdMotion.quick),
          decoration: BoxDecoration(
            color: reading ? c.goldSoft.withValues(alpha: child == null ? .55 : 1) : c.goldSoft.withValues(alpha: 0),
            borderRadius: MdRadius.rSm,
          ),
          child: child,
        ),
      ),
    );
  }
}
