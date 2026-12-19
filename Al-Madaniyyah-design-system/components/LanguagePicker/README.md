# LanguagePicker

The list of interface languages, in the onboarding (before the child plays) and in the parent area.

- **Consumer provides:** `locales` (from `mdLocales`), `selected`, `onSelected`.
- **Rows:** each language's own name in its own script and font (`MdLocale.uiFont`), with the English name in `caption` beside it, 56px rows. The current one is `brand-soft` with a check.
- **Default:** the phone's language when it is one of the 20, otherwise English, and Arabic stays available at the top.
- **Make clear:** a one-line note above the list: "Lessons are always in Arabic. This changes the app's words and voice." (in the current UI language).
- **Switching:** applies at once, no restart; direction flips with it. Voice prompts for that language are downloaded on first use if not bundled.
