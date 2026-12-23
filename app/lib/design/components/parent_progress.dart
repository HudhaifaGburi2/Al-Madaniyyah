// The parent area's main card: the weekly summary and a row per Qaida item with
// its mastery tag (design system: ParentProgress). Facts and one suggestion; no
// grades, no comparing children. Follows the system theme, light or dark.
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../md_theme.dart';
import '../tokens.dart';
import 'md_components.dart';

/// `fresh` is shown as "New".
enum MasteryStatus { mastered, practise, fresh }

@immutable
class ProgressRow {
  const ProgressRow({required this.glyph, required this.name, required this.status, this.mixedWith});
  final String glyph;

  /// The item's name in the UI language.
  final String name;
  final MasteryStatus status;

  /// The item the child confuses it with, when known (e.g. ح with ه).
  final String? mixedWith;
}

class ParentProgress extends StatelessWidget {
  const ParentProgress({super.key, required this.summary, required this.items});

  /// The weekly sentence written in the parent's language from progress numbers only.
  final String summary;
  final List<ProgressRow> items;

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    final c = md.colors;
    final t = L10n.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsetsDirectional.all(MdSpace.s4),
          decoration: BoxDecoration(
            color: c.surfaceRaised,
            borderRadius: MdRadius.rLg,
            boxShadow: MdShadow.card(Theme.of(context).brightness),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.weekTitle, style: md.text.heading),
              const SizedBox(height: MdSpace.s2),
              Text(summary, style: md.text.body),
              const SizedBox(height: MdSpace.s2),
              for (final row in items)
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: MdSize.tapParent),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(vertical: MdSpace.s1),
                    child: Row(
                      children: [
                        Container(
                          width: MdSize.tapParent,
                          height: MdSize.tapParent,
                          decoration: BoxDecoration(color: c.surfaceSunken, borderRadius: MdRadius.rMd),
                          // The row's text says the name; the glyph is not read out bare.
                          child: ExcludeSemantics(
                            child: FittedBox(child: QaidaText(row.glyph, size: QaidaSize.sm)),
                          ),
                        ),
                        const SizedBox(width: MdSpace.s3),
                        Expanded(
                          child: Text(row.mixedWith == null ? row.name : t.progressRowMixed(row.name, row.mixedWith!), style: md.text.body),
                        ),
                        _Tag(status: row.status),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: MdSpace.s2),
        Text(t.noRecordingsNote, style: md.text.caption),
      ],
    );
  }
}

/// Always a word, never colour alone.
class _Tag extends StatelessWidget {
  const _Tag({required this.status});
  final MasteryStatus status;

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    final c = md.colors;
    final t = L10n.of(context);
    final (word, bg, ink) = switch (status) {
      MasteryStatus.mastered => (t.tagMastered, c.brandSoft, c.brandStrong),
      MasteryStatus.practise => (t.tagPractise, c.coralSoft, c.coralInk),
      MasteryStatus.fresh => (t.tagNew, c.skySoft, c.skyStrong),
    };
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: MdSpace.s1),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(MdRadius.pill)),
      child: Text(
        word,
        style: md.text.caption.copyWith(fontWeight: FontWeight.w700, color: ink),
      ),
    );
  }
}
