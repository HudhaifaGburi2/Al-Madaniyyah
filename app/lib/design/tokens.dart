// المدنية design tokens. Mirrors tokens.json in the design system.
// Change values in the design system first, then here, so the two stay equal.
import 'package:flutter/widgets.dart';

/// Colour tokens for one theme (light or dark).
@immutable
class MdColorTokens {
  const MdColorTokens({
    required this.surface,
    required this.surfaceRaised,
    required this.surfaceSunken,
    required this.ink,
    required this.inkMuted,
    required this.line,
    required this.lineStrong,
    required this.brand,
    required this.brandStrong,
    required this.brandSoft,
    required this.onBrand,
    required this.gold,
    required this.goldInk,
    required this.goldSoft,
    required this.onGold,
    required this.sky,
    required this.skyStrong,
    required this.skySoft,
    required this.onSky,
    required this.coral,
    required this.coralInk,
    required this.coralSoft,
    required this.onCoral,
    required this.danger,
    required this.locked,
    required this.lockedInk,
    required this.focus,
    required this.scrim,
  });

  final Color surface, surfaceRaised, surfaceSunken;
  final Color ink, inkMuted, line, lineStrong;
  final Color brand, brandStrong, brandSoft, onBrand;
  final Color gold, goldInk, goldSoft, onGold;
  final Color sky, skyStrong, skySoft, onSky;
  final Color coral, coralInk, coralSoft, onCoral;
  final Color danger, locked, lockedInk, focus, scrim;

  static const light = MdColorTokens(
    surface: Color(0xFFFBF6EC),
    surfaceRaised: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFF3EBDC),
    ink: Color(0xFF2A2420),
    inkMuted: Color(0xFF6B5E52),
    line: Color(0xFFE4D8C4),
    lineStrong: Color(0xFF9A8A74),
    brand: Color(0xFF1B7353),
    brandStrong: Color(0xFF12553D),
    brandSoft: Color(0xFFD5EDE2),
    onBrand: Color(0xFFFFFFFF),
    gold: Color(0xFFF2B233),
    goldInk: Color(0xFF7A5200),
    goldSoft: Color(0xFFFCEBC2),
    onGold: Color(0xFF2A2420),
    sky: Color(0xFF2A6FB8),
    skyStrong: Color(0xFF1F5A99),
    skySoft: Color(0xFFDCEAF8),
    onSky: Color(0xFFFFFFFF),
    coral: Color(0xFFE2683C),
    coralInk: Color(0xFFA8401C),
    coralSoft: Color(0xFFFBE2D6),
    onCoral: Color(0xFF2A2420),
    danger: Color(0xFFB3261E),
    locked: Color(0xFFCBBFAE),
    lockedInk: Color(0xFF584D43),
    focus: Color(0xFF2A6FB8),
    scrim: Color(0x802A2420),
  );

  static const dark = MdColorTokens(
    surface: Color(0xFF15201B),
    surfaceRaised: Color(0xFF1F2C26),
    surfaceSunken: Color(0xFF101814),
    ink: Color(0xFFF4EEE3),
    inkMuted: Color(0xFFB9AE9F),
    line: Color(0xFF2E3B35),
    lineStrong: Color(0xFF6F8279),
    brand: Color(0xFF5CC79A),
    brandStrong: Color(0xFF86DDB7),
    brandSoft: Color(0xFF1F3B30),
    onBrand: Color(0xFF0E1A15),
    gold: Color(0xFFF5BF4F),
    goldInk: Color(0xFFF5BF4F),
    goldSoft: Color(0xFF3A3020),
    onGold: Color(0xFF2A2420),
    sky: Color(0xFF7DB4EE),
    skyStrong: Color(0xFFA9CEF5),
    skySoft: Color(0xFF1D3047),
    onSky: Color(0xFF0E1A15),
    coral: Color(0xFFF08A62),
    coralInk: Color(0xFFF4A07E),
    coralSoft: Color(0xFF432A20),
    onCoral: Color(0xFF0E1A15),
    danger: Color(0xFFFF8A80),
    locked: Color(0xFF3F4A44),
    lockedInk: Color(0xFFA89C8C),
    focus: Color(0xFF7DB4EE),
    scrim: Color(0x99000000),
  );

  MdColorTokens lerp(MdColorTokens o, double t) {
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return MdColorTokens(
      surface: l(surface, o.surface),
      surfaceRaised: l(surfaceRaised, o.surfaceRaised),
      surfaceSunken: l(surfaceSunken, o.surfaceSunken),
      ink: l(ink, o.ink),
      inkMuted: l(inkMuted, o.inkMuted),
      line: l(line, o.line),
      lineStrong: l(lineStrong, o.lineStrong),
      brand: l(brand, o.brand),
      brandStrong: l(brandStrong, o.brandStrong),
      brandSoft: l(brandSoft, o.brandSoft),
      onBrand: l(onBrand, o.onBrand),
      gold: l(gold, o.gold),
      goldInk: l(goldInk, o.goldInk),
      goldSoft: l(goldSoft, o.goldSoft),
      onGold: l(onGold, o.onGold),
      sky: l(sky, o.sky),
      skyStrong: l(skyStrong, o.skyStrong),
      skySoft: l(skySoft, o.skySoft),
      onSky: l(onSky, o.onSky),
      coral: l(coral, o.coral),
      coralInk: l(coralInk, o.coralInk),
      coralSoft: l(coralSoft, o.coralSoft),
      onCoral: l(onCoral, o.onCoral),
      danger: l(danger, o.danger),
      locked: l(locked, o.locked),
      lockedInk: l(lockedInk, o.lockedInk),
      focus: l(focus, o.focus),
      scrim: l(scrim, o.scrim),
    );
  }
}

/// Spacing scale (logical pixels). Use with EdgeInsetsDirectional, never EdgeInsets.only(left/right).
abstract final class MdSpace {
  static const double s1 = 4, s2 = 8, s3 = 12, s4 = 16, s5 = 24, s6 = 32, s7 = 48, s8 = 64;
}

abstract final class MdRadius {
  static const double sm = 12, md = 20, lg = 28, xl = 40, pill = 999;
  static const BorderRadius rSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius rMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius rLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius rXl = BorderRadius.all(Radius.circular(xl));
}

/// Shadows (tokens.json `shadow`). Kid buttons use [MdSize.pressDepth] instead.
abstract final class MdShadow {
  /// shadow-card: raised cards and sheets.
  static List<BoxShadow> card(Brightness b) => b == Brightness.light
      ? const [
          BoxShadow(color: Color(0x0F2A2420), offset: Offset(0, 2)),
          BoxShadow(color: Color(0x142A2420), offset: Offset(0, 8), blurRadius: 24),
        ]
      : const [
          BoxShadow(color: Color(0x4D000000), offset: Offset(0, 2)),
          BoxShadow(color: Color(0x59000000), offset: Offset(0, 8), blurRadius: 24),
        ];

  /// shadow-glow: the ring around the next level on the map.
  static List<BoxShadow> glow(Brightness b) => b == Brightness.light
      ? const [BoxShadow(color: Color(0x59F2B233), spreadRadius: 8)]
      : const [BoxShadow(color: Color(0x4DF5BF4F), spreadRadius: 8)];
}

/// Fixed sizes. Kid screens never use a tap target smaller than [tapKid].
abstract final class MdSize {
  static const double tapKid = 64, tapParent = 48;
  static const double micButton = 128, choiceTile = 136, choiceTileTablet = 160, mapNode = 88;

  /// A tablet: the shorter side is at least this wide.
  static const double tabletShortestSide = 600;
  static bool isTablet(Size screen) => screen.shortestSide >= tabletShortestSide;
  static const double pressDepth = 6; // the "3D" bottom edge of chunky buttons
  static const double iconSm = 24, iconMd = 32, iconLg = 48;
  static const double contentMaxWidth = 560; // tablets: centre the lesson column
}

/// Motion. Every animation must check [MdMotion.reduced] first.
abstract final class MdMotion {
  static const Duration tap = Duration(milliseconds: 90);
  static const Duration quick = Duration(milliseconds: 180);
  static const Duration standard = Duration(milliseconds: 280);
  static const Duration celebrate = Duration(milliseconds: 700);
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve bounce = Curves.elasticOut;

  /// True when the OS asks for less motion. Then show the end state at once.
  static bool reduced(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration of(BuildContext context, Duration d) => reduced(context) ? Duration.zero : d;
}

/// Font family names as declared in pubspec.yaml (bundled, so lessons work offline).
abstract final class MdFonts {
  static const quran = 'UthmanicHafs'; // lesson content only: KFGQPC HAFS Uthmanic Script (Madinah Mushaf)
  static const quranFallback = 'AmiriQuran';
  static const arabic = 'NotoNaskhArabic'; // UI in Arabic-script languages
  static const nastaliq = 'NotoNastaliqUrdu'; // optional Urdu UI style
  static const sans = 'NotoSans'; // Latin + Cyrillic UI
  static const bengali = 'NotoSansBengali';

  /// Fallback order so a mixed string (e.g. an Arabic letter inside French text) always renders.
  static const fallback = [sans, arabic, bengali];

  /// For lesson content: the Mushaf font first, then an open-licence Uthmani-style face.
  static const quranFallbacks = [quranFallback, arabic];
}
