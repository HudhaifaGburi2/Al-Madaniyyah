// The interface languages, each in its own script and font (design system: LanguagePicker).
// Lessons stay Arabic; this changes the app's words and voice.
import 'package:material_ui/material_ui.dart';

import '../icons.dart';

import '../../l10n/app_localizations.dart';
import '../locales.dart';
import '../md_theme.dart';
import '../tokens.dart';

class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key, required this.locales, required this.selected, required this.onSelected});

  final List<MdLocale> locales;
  final Locale selected;

  /// Applies at once, no restart; direction flips with it.
  final ValueChanged<Locale> onSelected;

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    final c = md.colors;
    final t = L10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(bottom: MdSpace.s3),
          child: Text(t.languageNote, style: md.text.body),
        ),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.surfaceRaised,
              borderRadius: MdRadius.rLg,
              boxShadow: MdShadow.card(Theme.of(context).brightness),
            ),
            child: ClipRRect(
              borderRadius: MdRadius.rLg,
              child: ListView.separated(
                itemCount: locales.length,
                separatorBuilder: (_, _) => Divider(height: 1, thickness: 1, color: c.line),
                itemBuilder: (context, i) {
                  final m = locales[i];
                  final on = m.locale == selected;
                  // Each language's name in its own script and line height, at the
                  // body size of the type scale.
                  final body = md.text.body;
                  final own = body.copyWith(
                    fontFamily: m.uiFont,
                    fontFamilyFallback: MdFonts.fallback,
                    height: body.height! / md.locale.lineHeightScale * m.lineHeightScale,
                    fontWeight: FontWeight.w500,
                    color: c.ink,
                  );
                  return Material(
                    color: on ? c.brandSoft : Colors.transparent,
                    child: InkWell(
                      onTap: () => onSelected(m.locale),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 56),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s4),
                          child: Row(
                            children: [
                              // Placed by the interface's direction; shaped by its own.
                              Expanded(
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Text(m.nativeName, style: own, textDirection: m.direction),
                                ),
                              ),
                              const SizedBox(width: MdSpace.s3),
                              Text(m.englishName, style: md.text.caption),
                              if (on) ...[
                                const SizedBox(width: MdSpace.s3),
                                Icon(MdIcons.check, size: MdSize.iconSm, color: c.brandStrong),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
