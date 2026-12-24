# Languages

21 interface languages, 20 of them chosen from the main languages of Muslim-majority countries (the same list as the plan; Hg can adjust it). Lesson content is always Arabic. Adding a language later is data only: no code changes.

## The launch set

| # | Language | Own name | Locale | Dir | UI font | Digits | Flutter system strings |
|---|---|---|---|---|---|---|---|
| 1 | Arabic | العربية | `ar` | RTL | Noto Naskh Arabic | Western 0–9 (Eastern ٠–٩ as an option) | built in |
| 2 | English | English | `en` | LTR | Noto Sans | 0–9 | built in |
| 3 | Urdu | اردو | `ur` | RTL | Noto Naskh Arabic (Nastaliq option) | ۰–۹ | built in |
| 4 | Indonesian | Bahasa Indonesia | `id` | LTR | Noto Sans | 0–9 | built in |
| 5 | Bengali | বাংলা | `bn` | LTR | Noto Sans Bengali | ০–৯ | built in |
| 6 | Turkish | Türkçe | `tr` | LTR | Noto Sans | 0–9 | built in |
| 7 | Persian | فارسی | `fa` | RTL | Noto Naskh Arabic | ۰–۹ | built in |
| 8 | Malay | Bahasa Melayu | `ms` | LTR | Noto Sans | 0–9 | built in |
| 9 | Hausa | Hausa | `ha` | LTR | Noto Sans | 0–9 | fallback: English |
| 10 | Swahili | Kiswahili | `sw` | LTR | Noto Sans | 0–9 | built in |
| 11 | French | Français | `fr` | LTR | Noto Sans | 0–9 | built in |
| 12 | Pashto | پښتو | `ps` | RTL | Noto Naskh Arabic | ۰–۹ | Material built in; Cupertino fallback: Arabic |
| 13 | Uzbek (Latin) | Oʻzbekcha | `uz` | LTR | Noto Sans | 0–9 | built in |
| 14 | Punjabi (Shahmukhi) | پنجابی | `pa-Arab` | RTL | Noto Naskh Arabic | ۰–۹ | fallback: Urdu |
| 15 | Somali | Soomaali | `so` | LTR | Noto Sans | 0–9 | fallback: English |
| 16 | Azerbaijani (Latin) | Azərbaycanca | `az` | LTR | Noto Sans | 0–9 | built in |
| 17 | Kazakh (Cyrillic) | Қазақ тілі | `kk` | LTR | Noto Sans | 0–9 | built in |
| 18 | Kurdish (Sorani) | کوردیی ناوەندی | `ckb` | RTL | Noto Naskh Arabic | ٠–٩ | fallback: Arabic |
| 19 | Sindhi | سنڌي | `sd` | RTL | Noto Naskh Arabic | 0–9 | fallback: Urdu |
| 20 | Russian | Русский | `ru` | LTR | Noto Sans | 0–9 | built in |
| 21 | Kyrgyz (Cyrillic) | Кыргызча | `ky` | LTR | Noto Sans | 0–9 | built in |

Translated today: Arabic, English, Persian, Uzbek, Kazakh, Kyrgyz (`mdReadyLanguages` in `app/lib/design/locales.dart`). The last four still wait for a native speaker's reading. A phone in any other language gets English.

7 right-to-left, 14 left-to-right; 4 scripts (Arabic, Latin, Cyrillic, Bengali), all covered by 3 bundled UI fonts.

"Flutter system strings" are the few words Flutter's own widgets show (date pickers, "Back" for screen readers). Our own text always comes from our ARB files. Where Flutter has none, the kit borrows a close language, and also forces the right text direction, because Flutter on its own treats only ar, fa, he, ps and ur as RTL (so Sorani, Sindhi and Shahmukhi Punjabi would otherwise lay out left to right). This is checked by a test per locale in the kit.

## Rules for every language

- **Strings:** all interface text lives in `lib/l10n/app_<locale>.arb`, English as the template. No text inside images, no string concatenation (use ICU placeholders), plurals with ICU `plural` (Arabic needs zero, one, two, few, many, other).
- **Punjabi:** ship `app_pa.arb` (a copy of Shahmukhi) next to `app_pa_Arab.arb`; Flutter's generator needs the base file.
- **Length:** French, Russian, Indonesian and Malay run up to 35% longer than English. Buttons allow 2 lines, titles wrap, nothing has a fixed width except tiles and the mic.
- **Voice prompts:** about 60 short prompts per language (each instruction and feedback line), stored as `assets/voice/<locale>/<key>.m4a` with the same keys as the ARB file. Start with good text-to-speech and replace with native voices; a missing file falls back to English voice plus on-screen text.
- **Digits:** stars, streak days and level numbers use the locale's digits via `mdDigits()`. Arabic defaults to Western digits (as most Arabic kids' books in the Gulf do) with Eastern Arabic as a parent setting.
- **Week start and dates:** from the locale (`MaterialLocalizations.firstDayOfWeekIndex`), parent area only.
- **Mixed text:** an Arabic letter inside an LTR sentence ("Find بَ") is wrapped as its own RTL span (`QaidaText` or a `TextSpan` with the `quran` font) so it never breaks the line order.
- **Review:** a native speaker reviews each language's text and voice before it ships, ideally a parent or teacher from that community.
- **Store listing:** title, subtitle and screenshots per language, screenshots taken with the real RTL or LTR layout.

## Adding a language later

1. Add one `MdLocale` line in `lib/design/locales.dart` (own name, direction, script, digits, and a `materialFallback` if Flutter has no strings for it).
2. Add `app_<locale>.arb` and run `flutter gen-l10n`. Add the letters' `names` in `app/assets/content`, the parents' answers in `services/tutor/tutor/translations.py` (then `python -m tutor.export`), the code to `mdReadyLanguages`, and to `CFBundleLocalizations` in `Info.plist`.
3. Add its voice prompts folder.
4. If it needs a new script (e.g. Tamil, Thai, Devanagari, Ethiopic), add that Noto font to `pubspec.yaml` and `MdFonts.fallback`, and a type style for it here.
5. Run the per-locale test, check the four key screens (map, level, feedback, parent) in it, and get the native review.

Good next candidates: Amharic, Tamil, Hindi, Gujarati, Tajik, Turkmen, Albanian, Bosnian, Dari, Uyghur, Javanese, Sundanese, Fula, Wolof, Dhivehi, Spanish, German. Each script beyond the four above needs one more Noto font.
