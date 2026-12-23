// A fruit waiting for the parents to give, in the parent area. The app only suggests:
// there is nothing to buy here.
import 'package:material_ui/material_ui.dart';

import '../content/library.dart';
import '../design/components/md_components.dart';
import '../design/grove/fruit.dart';
import '../design/icons.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../progress/gifts.dart';
import '../progress/progress_store.dart';
import 'child_editor.dart';
import 'gift_words.dart';

/// The letters that earned a gift, as the lessons show them.
class GiftLetters extends StatelessWidget {
  const GiftLetters({super.key, required this.gift, required this.content, this.size = 56});
  final Gift gift;
  final ContentLibrary content;
  final double size;

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    final locale = Localizations.localeOf(context);
    return Directionality(
      textDirection: TextDirection.rtl, // letters follow the book's order
      child: Wrap(
        spacing: MdSpace.s2,
        runSpacing: MdSpace.s2,
        alignment: WrapAlignment.center,
        children: [
          for (final s in content.sections)
            for (final l in content.levelsFor(s.id))
              if (gift.steps.contains(l.id))
                Semantics(
                  label: (l.letter ?? l.items.first).nameFor(locale),
                  excludeSemantics: true,
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(color: md.colors.brandSoft, borderRadius: MdRadius.rMd),
                    child: FittedBox(
                      child: QaidaText(l.items.first.text, size: QaidaSize.sm, color: md.colors.brandStrong),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class GiftCard extends StatelessWidget {
  const GiftCard({super.key, required this.progress, required this.content, required this.child, required this.gift});
  final ProgressStore progress;
  final ContentLibrary content;
  final ChildProfile child;
  final Gift gift;

  static Key givenKey(String childId, int number) => Key('gift-given-$childId-$number');
  static Key anotherKey(String childId, int number) => Key('gift-another-$childId-$number');

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(MdSpace.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                FruitPicture(gift.fruit, size: 72),
                const SizedBox(width: MdSpace.s4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.fruitWaitingFor(childName(t, md.locale, progress, child)), style: md.text.label),
                      const SizedBox(height: MdSpace.s1),
                      Text(t.fruitEarnedBy(child.girl == true ? 'girl' : 'other', fruitWord(t, gift.fruit)), style: md.text.body),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: MdSpace.s3),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: GiftLetters(gift: gift, content: content, size: MdSize.tapParent),
            ),
            const SizedBox(height: MdSpace.s3),
            Wrap(
              spacing: MdSpace.s3,
              runSpacing: MdSpace.s2,
              children: [
                FilledButton.icon(
                  key: givenKey(child.id, gift.number),
                  onPressed: () => progress.updateGift(child.id, gift.number, given: true),
                  icon: const Icon(MdIcons.check),
                  label: Text(t.fruitGive),
                ),
                OutlinedButton(
                  key: anotherKey(child.id, gift.number),
                  onPressed: () =>
                      progress.updateGift(child.id, gift.number, fruit: Fruit.values[(gift.fruit.index + 1) % Fruit.values.length]),
                  child: Text(t.fruitAnother),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
