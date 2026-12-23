# Flutter

The design system shipped as a small Flutter kit (`flutter-kit.zip` here). In this repo the kit has grown into the app at `app/`, which is where the code below now lives; the zip is the original kit. It was built and tested on Flutter 3.50.3 (stable) with Dart 3.14: `flutter analyze` is clean apart from notices that `package:flutter/material.dart` is moving to the new `material_ui` package (still works; migrate when you upgrade), and `flutter test` passes 21 tests, one per launch language plus digits.

## Files

| File | What it gives you |
|---|---|
| `lib/design/tokens.dart` | `MdColorTokens.light/.dark`, `MdSpace`, `MdRadius`, `MdShadow`, `MdSize`, `MdMotion`, `MdFonts`. Same names and values as the tokens here. |
| `lib/design/md_theme.dart` | `buildMdTheme(brightness:, locale:)` → `ThemeData` with the colour scheme, text theme, buttons, cards, inputs; `MdTheme` ThemeExtension (`MdTheme.of(context).colors.gold`, `.text.label`); `MdQaidaStyle` for lesson glyphs. |
| `lib/design/locales.dart` | `mdLocales` (the 20 languages: own name, direction, script, font, digits, fallback), `mdLocaleFor()`, `mdDigits()`. |
| `lib/design/fallback_localizations.dart` | `mdFallbackDelegates`: right direction and system strings for ckb, sd, ha, so, ps, pa-Arab. |
| `lib/design/components/md_components.dart` | `QaidaText`, `ChunkyButton`, `ChoiceTile`, `MicButton`, `StarRow`, `FeedbackBanner`; `MdButtonSound` (the soft tap a ChunkyButton makes on release, supplied by the app) and `PulseOnce` (grow a little and back, once; off under reduced motion). |
| `lib/design/components/letter_card.dart` | `LetterCard`, `PlayButton`. |
| `lib/design/components/lesson_progress.dart` | `LessonProgress`. |
| `lib/design/components/letter_tile.dart` | `LetterTile`, one letter of a lesson. It replaced `MapNode` on 2026-12-23 (D-20). |
| `lib/design/components/trace_pad.dart` | `TracePad` (rules in `lib/lesson/tracing.dart`). |
| `lib/design/components/book_page.dart` | `BookPageView`, the printed page (see BookPage). |
| `lib/design/components/round_buttons.dart` | `MdRoundButton`, `MdCloseButton`. |
| `lib/design/components/companion_plant.dart` | `CompanionPlant`. |
| `lib/design/components/badge_sticker.dart` | `BadgeSticker`. |
| `lib/design/components/streak_chip.dart` | `StreakChip`. |
| `lib/design/components/language_picker.dart` | `LanguagePicker`. |
| `lib/design/components/parent_gate.dart` | `ParentGate`. |
| `lib/design/components/parent_progress.dart` | `ParentProgress`. |
| `lib/design/components/profile_avatar.dart` | `ProfileAvatar` (see ProfileAvatar). |
| `lib/design/focus_ring.dart` | `MdFocusRingLayer`: the focus ring (3px `focus`, 4px outside) around whatever holds keyboard or switch focus, drawn once over the app; never for a finger. |
| `lib/l10n/*.arb`, `l10n.yaml` | ARB template in English, full Arabic, stubs for the other 18. |
| `lib/main.dart` | A demo level wiring everything, with a language switcher. |
| `test/widget_test.dart` | Pumps the app in every locale and checks it lays out in the right direction with no errors. |

## Wiring

```dart
MaterialApp(
  locale: locale,
  supportedLocales: mdLocales.map((m) => m.locale),
  localizationsDelegates: const [
    ...mdFallbackDelegates,            // first: Flutter uses the first delegate that supports a locale
    L10n.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ],
  theme: buildMdTheme(brightness: Brightness.light, locale: mdLocaleFor(locale)),
  darkTheme: buildMdTheme(brightness: Brightness.dark, locale: mdLocaleFor(locale)),
  themeMode: ThemeMode.light,          // kid screens; wrap the parent area in Theme(data: dark or light per system)
  builder: (context, child) => MdButtonSound(
    onRelease: playTap,                // the app's soft tap; leave MdButtonSound out for silence
    child: MdFocusRingLayer(
      child: MediaQuery.withClampedTextScaling(maxScaleFactor: 1.5, child: child!),
    ),
  ),
)
```

## Rules in code

- **Direction:** use `EdgeInsetsDirectional`, `AlignmentDirectional`, `PositionedDirectional`, `TextAlign.start/end`, `BorderRadiusDirectional`. A lint-like check: search the code for `EdgeInsets.only(left` and `Alignment.centerLeft` before each release.
- **Lesson text:** always `QaidaText(...)`, which forces RTL, `locale: ar`, the Qaida font and no text scaling.
- **Colours:** only from `Theme.of(context).colorScheme` or `MdTheme.of(context).colors`; never `Color(0x…)` in a screen.
- **Motion:** pass durations through `MdMotion.of(context, MdMotion.standard)` so Reduce Motion gives zero.
- **Fonts:** bundle the font files (list in `pubspec.yaml`; lesson font `UthmanicHafs` from fonts.qurancomplex.gov.sa, with `AmiriQuran` as fallback); no runtime font download, lessons must work offline.
- **Tap targets:** `MdSize.tapKid` on child screens, `MdSize.tapParent` in the parent area.
- **Icons:** `Icons.*_rounded`; mirror only directional ones (`Directionality.of(context) == TextDirection.rtl`).
- **Golden tests:** add a golden per key screen in `ar` and `en` at a phone and a tablet size; it catches RTL slips early.
- **Screen readers:** a glyph is read by its name, never as bare text: give `QaidaText` a `semanticsLabel`, or hide it with `ExcludeSemantics` when the control around it already says the name (as `ChoiceTile` and `ParentProgress` do). Feedback that appears after a tap is a live region of its own (`Semantics(container: true, liveRegion: true)`).
- **Tablets:** `MdSize.isTablet(size)` (shorter side 600 or more); lesson columns and the parent area are centred at `MdSize.contentMaxWidth`.

## Material slots

| ColorScheme | Token |
|---|---|
| primary / onPrimary | `brand` / `on-brand` |
| primaryContainer / onPrimaryContainer | `brand-soft` / `brand-strong` |
| secondary / onSecondary | `sky` / `on-sky` |
| secondaryContainer / onSecondaryContainer | `sky-soft` / `sky-strong` |
| tertiary / onTertiary | `gold` / `on-gold` |
| tertiaryContainer / onTertiaryContainer | `gold-soft` / `gold-ink` |
| error | `danger` (parent area only) |
| surface / onSurface / onSurfaceVariant | `surface` / `ink` / `ink-muted` |
| surfaceContainerLowest / surfaceContainer | `surface-sunken` / `surface-raised` |
| outline / outlineVariant | `line-strong` / `line` |

Coral, locked and focus have no Material slot: read them from `MdTheme.of(context).colors`.

| Text theme | Style |
|---|---|
| displaySmall | `display` (in Arabic-script locales: Noto Naskh Arabic, line height ×1.25, matching the `-ar` styles) |
| headlineMedium | `title` |
| titleLarge | `heading` |
| bodyLarge | `body-kid` |
| bodyMedium | `body` |
| labelLarge | `label` |
| bodySmall | `caption` |
