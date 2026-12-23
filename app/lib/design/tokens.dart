// المدنية design tokens. The values come from MOBILE_DESIGN_SYSTEM.md (docs/), the
// design system Hg chose on 2026-12-23: green is the brand, gold is honour, white
// cards on a flat light ground. Change values there first, then here.
// Where the system's value is too pale for a child to read or see (3:1 for lines and
// icons, 4.5:1 for words), the nearest darker shade stands in, and says so.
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
    surface: Color(0xFFFAFAFA),
    surfaceRaised: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFF5F5F5),
    ink: Color(0xFF212121),
    inkMuted: Color(0xFF616161),
    line: Color(0xFFE0E0E0),
    lineStrong: Color(0xFF757575), // edges of things to tap; the system's #9E9E9E is under 3:1
    brand: Color(0xFF1B5E20),
    brandStrong: Color(0xFF003300),
    brandSoft: Color(0xFFE8F1E9),
    onBrand: Color(0xFFFFFFFF),
    gold: Color(0xFFF9A825),
    goldInk: Color(0xFF8A5000), // words on the gold tint; the system's #B26A00 is under 4.5:1
    goldSoft: Color(0xFFFEF3D8),
    onGold: Color(0xFF212121),
    sky: Color(0xFF1976D2),
    skyStrong: Color(0xFF0D47A1),
    skySoft: Color(0xFFE3EEFB),
    onSky: Color(0xFFFFFFFF),
    coral: Color(0xFFFFA000),
    coralInk: Color(0xFF8A5000),
    coralSoft: Color(0xFFFFF3DC),
    onCoral: Color(0xFF212121),
    danger: Color(0xFFD32F2F),
    locked: Color(0xFFE0E0E0),
    lockedInk: Color(0xFF616161),
    focus: Color(0xFF1976D2),
    scrim: Color(0x80000000),
  );

  static const dark = MdColorTokens(
    surface: Color(0xFF121212),
    surfaceRaised: Color(0xFF1E1E1E),
    surfaceSunken: Color(0xFF0A0A0A),
    ink: Color(0xFFFFFFFF),
    inkMuted: Color(0xFFBDBDBD),
    line: Color(0xFF333333),
    lineStrong: Color(0xFF8A8A8A),
    brand: Color(0xFF81C784),
    brandStrong: Color(0xFFA5D6A7),
    brandSoft: Color(0xFF1B3A1E),
    onBrand: Color(0xFF0A1F0B),
    gold: Color(0xFFF9A825),
    goldInk: Color(0xFFF9C25F),
    goldSoft: Color(0xFF3A2E12),
    onGold: Color(0xFF212121),
    sky: Color(0xFF90CAF9),
    skyStrong: Color(0xFFBBDEFB),
    skySoft: Color(0xFF16304A),
    onSky: Color(0xFF0A1A2A),
    coral: Color(0xFFFFB74D),
    coralInk: Color(0xFFFFC873),
    coralSoft: Color(0xFF3A2A10),
    onCoral: Color(0xFF212121),
    danger: Color(0xFFEF9A9A),
    locked: Color(0xFF424242),
    lockedInk: Color(0xFFBDBDBD),
    focus: Color(0xFF90CAF9),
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
  /// sm: small details; md: buttons and inputs; lg: cards and tiles; xl: hero cards and sheets.
  static const double sm = 4, md = 8, lg = 12, xl = 16, pill = 999;
  static const BorderRadius rSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius rMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius rLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius rXl = BorderRadius.all(Radius.circular(xl));
}

/// Soft shadows; white cards have a shadow and no border.
abstract final class MdShadow {
  /// Cards (md): 0 2 6 at 12%.
  static List<BoxShadow> card(Brightness b) => [
    BoxShadow(color: Color(b == Brightness.light ? 0x1F000000 : 0x66000000), offset: const Offset(0, 2), blurRadius: 6),
  ];

  /// Buttons and small cards (sm): 0 1 2 at 10%.
  static const List<BoxShadow> small = [BoxShadow(color: Color(0x1A000000), offset: Offset(0, 1), blurRadius: 2)];

  /// Bars and sheets over the page (lg): 0 4 14 at 15%.
  static const List<BoxShadow> large = [BoxShadow(color: Color(0x26000000), offset: Offset(0, 4), blurRadius: 14)];

  /// shadow-glow: the ring around the next level on the map.
  static List<BoxShadow> glow(Brightness b) => b == Brightness.light
      ? const [BoxShadow(color: Color(0x59F9A825), spreadRadius: 8)]
      : const [BoxShadow(color: Color(0x4DF9A825), spreadRadius: 8)];
}

/// Fixed sizes. Kid screens never use a tap target smaller than [tapKid].
abstract final class MdSize {
  static const double tapKid = 64, tapParent = 48;
  static const double micButton = 128, choiceTile = 136, choiceTileTablet = 160, letterTile = 104;

  /// A tablet: the shorter side is at least this wide.
  static const double tabletShortestSide = 600;
  static bool isTablet(Size screen) => screen.shortestSide >= tabletShortestSide;
  static const double iconSm = 24, iconMd = 32, iconLg = 48;
  static const double contentMaxWidth = 560; // tablets: centre the lesson column
}

/// The only gradients: green, for banners, heroes and medallions.
abstract final class MdGradient {
  static const green = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [Color(0xFF1B5E20), Color(0xFF003300)],
  );
  static const softGreen = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [Color(0xFF2E7D32), Color(0xFF003300)],
  );
}

/// The palm grove: the opening walk, the hill of gates and the place a child
/// draws in. Pale, so words and letters in front always stand out.
abstract final class MdGrove {
  static const sky = Color(0xFFF1F6F1);
  static const farHill = Color(0xFFDCE9DD);
  static const nearHill = Color(0xFFC5DCC7);
  static const ground = Color(0xFFB2CFB5);
  static const path = Color(0xFFF7EBD0);
  static const trunk = Color(0xFFB08D57), trunkMark = Color(0xFF8F6F40);
  static const frond = Color(0xFF2E7D32), frondLight = Color(0xFF4CAF50), frondFar = Color(0xFF9CC5A0);
  static const date = Color(0xFFF9A825);
  static const wood = Color(0xFF8D6A3B), woodDark = Color(0xFF6B4E28), woodLight = Color(0xFFB08D57);
  static const signGreen = Color(0xFF1B5E20);
  static const wall = Color(0xFFEAD9B5), wallEdge = Color(0xFFD2BC8E);
}

/// The fruits a family is offered (design/grove/fruit.dart). Only pictures use these.
abstract final class MdFruit {
  static const date = Color(0xFF7B3F1D), dateLight = Color(0xFFA9622F);
  static const banana = Color(0xFFFBC02D), bananaDark = Color(0xFFE09B12), tip = Color(0xFF5D4323);
  static const red = Color(0xFFC62828), redLight = Color(0xFFE25B52);
  static const orange = Color(0xFFF57C00), orangeLight = Color(0xFFFFA94D);
  static const purple = Color(0xFF5E3A87), purpleLight = Color(0xFF8A66B5);
  static const seeds = Color(0xFFB3203A), flesh = Color(0xFFF6C9A8);
  static const rind = Color(0xFF2E7D32), rindPale = Color(0xFFE3F1D5), melon = Color(0xFFE5484D), pip = Color(0xFF3A2418);
  static const shine = Color(0x59FFFFFF);
}

/// Motion. Every animation must check [MdMotion.reduced] first.
abstract final class MdMotion {
  static const Duration tap = Duration(milliseconds: 90);
  static const Duration quick = Duration(milliseconds: 180);
  static const Duration standard = Duration(milliseconds: 280);
  static const Duration celebrate = Duration(milliseconds: 700);
  static const double pressedOpacity = .75; // touch feedback is opacity, not colour or movement
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;

  /// True when the OS asks for less motion. Then show the end state at once.
  static bool reduced(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration of(BuildContext context, Duration d) => reduced(context) ? Duration.zero : d;
}

/// Font family names as declared in pubspec.yaml (bundled, so lessons work offline).
abstract final class MdFonts {
  static const quran = 'UthmanicHafs'; // lesson content only: KFGQPC HAFS Uthmanic Script (Madinah Mushaf)
  static const quranFallback = 'AmiriQuran';
  static const cairo = 'Cairo'; // headings and body, wherever it has the language's letters
  static const tajawal = 'Tajawal'; // captions and dense text
  static const arabic = 'NotoNaskhArabic'; // Arabic-script languages Cairo does not cover
  static const nastaliq = 'NotoNastaliqUrdu'; // optional Urdu UI style
  static const sans = 'NotoSans'; // Cyrillic, and Latin letters Cairo lacks
  static const bengali = 'NotoSansBengali';

  /// Fallback order so a mixed string (e.g. an Arabic letter inside French text) always renders.
  static const fallback = [sans, arabic, bengali];

  /// For lesson content: the Mushaf font first, then an open-licence Uthmani-style face.
  static const quranFallbacks = [quranFallback, arabic];
}
