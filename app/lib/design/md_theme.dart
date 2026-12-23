// Builds ThemeData from the tokens, and exposes the tokens Material has no slot for
// through a ThemeExtension:  final md = MdTheme.of(context);  md.colors.gold
import 'package:material_ui/material_ui.dart';

import 'locales.dart';
import 'tokens.dart';

/// Text styles of the interface, already set in the right font for the UI language.
@immutable
class MdTextStyles {
  const MdTextStyles({
    required this.display,
    required this.title,
    required this.heading,
    required this.bodyKid,
    required this.body,
    required this.label,
    required this.caption,
    required this.number,
  });
  final TextStyle display, title, heading, bodyKid, body, label, caption, number;

  factory MdTextStyles.forLocale(MdLocale l, Color ink, Color muted) {
    final s = l.lineHeightScale;
    TextStyle t(double size, double height, FontWeight w, {Color? c, String? font}) => TextStyle(
      fontFamily: font ?? l.uiFont,
      fontFamilyFallback: MdFonts.fallback,
      fontSize: size,
      height: height * s,
      fontWeight: w,
      color: c ?? ink,
      leadingDistribution: TextLeadingDistribution.even,
    );
    return MdTextStyles(
      display: t(30, 1.2, FontWeight.w700),
      title: t(24, 1.3, FontWeight.w700),
      heading: t(20, 1.3, FontWeight.w700),
      bodyKid: t(18, 1.5, FontWeight.w600),
      body: t(16, 1.6, FontWeight.w400),
      label: t(18, 1.3, FontWeight.w700),
      caption: t(14, 1.5, FontWeight.w500, c: muted, font: l.captionFont),
      number: t(30, 1.2, FontWeight.w700),
    );
  }

  MdTextStyles lerp(MdTextStyles o, double v) => MdTextStyles(
    display: TextStyle.lerp(display, o.display, v)!,
    title: TextStyle.lerp(title, o.title, v)!,
    heading: TextStyle.lerp(heading, o.heading, v)!,
    bodyKid: TextStyle.lerp(bodyKid, o.bodyKid, v)!,
    body: TextStyle.lerp(body, o.body, v)!,
    label: TextStyle.lerp(label, o.label, v)!,
    caption: TextStyle.lerp(caption, o.caption, v)!,
    number: TextStyle.lerp(number, o.number, v)!,
  );
}

/// Lesson content (Qaida letters, syllables, words). Always Arabic, always RTL, whatever the UI language.
abstract final class MdQaidaStyle {
  static TextStyle _q(double size, Color c, {double height = 1.6}) => TextStyle(
    fontFamily: MdFonts.quran,
    fontFamilyFallback: MdFonts.quranFallbacks,
    fontSize: size,
    height: height,
    color: c,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// How far to raise Qaida [text], as a fraction of its font size, so it sits in the
  /// middle of its box. Amiri Quran's ascent (1.815em) leaves room for stacked marks,
  /// so at height 1.6 with even leading the baseline lands 1.38em down the 1.6em box
  /// and a bare letter paints at the bottom, spilling out of it. Measured ink, from
  /// the baseline: bare letters +0.36 to -0.26em (ب), marks above reach +1.16em
  /// (dammatan), kasra -0.55em. Together that is more than the box, so the lift
  /// depends on which marks the text has.
  /// Measure again if the Qaida font changes (tracker IN-09): test/qaida_text_test.dart.
  static double inkLift(String text) {
    var lift = 0.4; // bare letters: ب sits a touch low, ا a touch high
    if (_marksAbove.hasMatch(text)) lift -= 0.2;
    if (_marksBelow.hasMatch(text)) lift += 0.1;
    return lift;
  }

  /// Fathatan, dammatan, fatha, damma, shadda, sukun, maddah, hamza above, dagger alif.
  static final _marksAbove = RegExp('[\u064B\u064C\u064E\u064F\u0651\u0652\u0653\u0654\u0670]');

  /// Kasratan, kasra, hamza below.
  static final _marksBelow = RegExp('[\u064D\u0650\u0655]');

  /// The board over the field's gate; the painter scales it to the board.
  static const gateSign = TextStyle(
    fontFamily: MdFonts.cairo,
    fontWeight: FontWeight.w700,
    fontSize: 100,
    height: 1.3,
    color: MdGrove.path,
  );
  static TextStyle glyphXl(Color c) => _q(168, c); // one letter on the Listen card
  static TextStyle glyphLg(Color c) => _q(112, c); // a syllable / joined form
  static TextStyle glyphMd(Color c) => _q(64, c); // inside a choice tile
  static TextStyle glyphSm(Color c) => _q(40, c, height: 1.7); // words and short ayat lines
}

class MdTheme extends ThemeExtension<MdTheme> {
  const MdTheme({required this.colors, required this.text, required this.locale});
  final MdColorTokens colors;
  final MdTextStyles text;
  final MdLocale locale;

  static MdTheme of(BuildContext context) => Theme.of(context).extension<MdTheme>()!;

  @override
  MdTheme copyWith({MdColorTokens? colors, MdTextStyles? text, MdLocale? locale}) =>
      MdTheme(colors: colors ?? this.colors, text: text ?? this.text, locale: locale ?? this.locale);

  @override
  MdTheme lerp(MdTheme? other, double t) => other == null
      ? this
      : MdTheme(colors: colors.lerp(other.colors, t), text: text.lerp(other.text, t), locale: t < .5 ? locale : other.locale);
}

ThemeData buildMdTheme({required Brightness brightness, required MdLocale locale}) {
  final c = brightness == Brightness.light ? MdColorTokens.light : MdColorTokens.dark;
  final text = MdTextStyles.forLocale(locale, c.ink, c.inkMuted);

  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.brand,
    onPrimary: c.onBrand,
    primaryContainer: c.brandSoft,
    onPrimaryContainer: c.brandStrong,
    secondary: c.sky,
    onSecondary: c.onSky,
    secondaryContainer: c.brandSoft,
    onSecondaryContainer: c.skyStrong,
    tertiary: c.gold,
    onTertiary: c.onGold,
    tertiaryContainer: c.goldSoft,
    onTertiaryContainer: c.goldInk,
    error: c.danger,
    onError: c.onBrand, // white on red in light, dark ink on light red in dark
    surface: c.surface,
    onSurface: c.ink,
    onSurfaceVariant: c.inkMuted,
    surfaceContainerLowest: c.surfaceSunken,
    surfaceContainer: c.surfaceRaised,
    surfaceContainerHigh: c.surfaceRaised,
    outline: c.lineStrong,
    outlineVariant: c.line,
    scrim: c.scrim,
  );

  final button = RoundedRectangleBorder(borderRadius: MdRadius.rMd);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.surface,
    fontFamily: locale.uiFont,
    fontFamilyFallback: MdFonts.fallback,
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    textTheme: TextTheme(
      displaySmall: text.display,
      headlineMedium: text.title,
      titleLarge: text.heading,
      bodyLarge: text.bodyKid,
      bodyMedium: text.body,
      labelLarge: text.label,
      bodySmall: text.caption,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(MdSize.tapParent, MdSize.tapParent), shape: button, textStyle: text.label),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(MdSize.tapParent, MdSize.tapParent),
        shape: button,
        side: BorderSide(color: c.brand, width: 2),
        foregroundColor: c.brand,
        textStyle: text.label,
      ),
    ),
    cardTheme: CardThemeData(
      color: c.surfaceRaised,
      elevation: 2, // a soft shadow, no border
      shadowColor: c.scrim,
      surfaceTintColor: c.surfaceRaised,
      shape: const RoundedRectangleBorder(borderRadius: MdRadius.rLg),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      border: OutlineInputBorder(
        borderRadius: MdRadius.rMd,
        borderSide: BorderSide(color: c.lineStrong),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: MdRadius.rMd,
        borderSide: BorderSide(color: c.brand, width: 2),
      ),
    ),
    focusColor: c.focus.withValues(alpha: .24),
    splashFactory: InkRipple.splashFactory,
    extensions: [MdTheme(colors: c, text: text, locale: locale)],
  );
}
