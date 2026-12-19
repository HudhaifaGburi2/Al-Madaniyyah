المدنية (Al-Madaniyyah) is a calm, warm, fully free app that teaches children aged about 5 to 10 to read Arabic through القاعدة المدنية, on their own, with a parent sometimes nearby. Every rule here serves a child who may not read yet, holding a phone, often in a language other than Arabic.

## Principles

1. **Voice before text.** Every instruction is spoken. Text on kid screens is a label for the voice, never the only cue. Keep kid sentences under 8 words.
2. **One thing per screen.** One glyph, one question, one big action. If a screen needs two ChunkyButtons in `brand`, it is two screens.
3. **Kind and honest.** Never say "wrong". Say "Close! Listen again." But never call a sound right when the AI ear is unsure: show `couldntHear` instead.
4. **Calm rewards.** Stars, a streak with a shield, stickers and a growing palm. No ads, no shop, no coins, no leaderboards, no timers, no lives. The app is free and has no purchase UI anywhere.
5. **The Qaida is always Arabic.** Lesson content is RTL Arabic in the Qaida font in every language. Only the interface, the spoken prompts and the parent area are translated.
6. **Both directions are first class.** Build with start/end, never left/right. Test every screen in Arabic and in English before merging.

## Content fundamentals

- **Voice:** a gentle older sibling. Second person, short, present tense: "Find بَ", "Say it", "You did it!". The parent area speaks to grown-ups plainly, in full sentences.
- **Casing:** sentence case in Latin scripts ("Listen again", not "Listen Again"). No ALL CAPS.
- **Praise effort, not talent:** "You kept trying!" over "You're so smart!".
- **Names:** letters are named in the UI language's usual way ("Ba", "Ḥa") in captions, but the glyph itself is the hero.
- **No emoji** in UI strings. Icons are line icons from the set below.
- **Numbers:** written in the locale's digits (see Languages).
- **Real copy:** Listen · Find it · Trace it · Say it · "Close! Listen again and try once more." · "I couldn't hear you. Hold the phone closer." · "Grown-ups: press and hold for 3 seconds".

## Colour

- Grounds: `surface` for every kid screen, `surface-raised` for cards and tiles, `surface-sunken` for wells (trace pad, path track).
- Text: `ink` on all grounds and every `-soft` fill; `ink-muted` only for captions on `surface` and `surface-raised`.
- Meaning is fixed, so a child learns it: `brand` = go / right / current, `sky` = sound and listening, `gold` = rewards only, `coral` = the mic recording and (as `coral-soft` + `coral-ink`) try again. `danger` exists only in the parent area.
- Right and try-again always differ in lightness and icon (solid `brand` with a check vs light `coral-soft` with a replay), never hue alone.
- Text on a solid fill uses its `on-` token (`on-brand`, `on-sky`, `on-gold`, `on-coral`), never literal white.
- Kid screens stay in the light theme. The dark theme is for the parent area and night reading when the system asks for it.
- Each Qaida world on the map takes one `-soft` tint for its background band, in order: `brand-soft`, `sky-soft`, `gold-soft`, `coral-soft`, then repeat.

## Type

- Lesson content: `glyph-xl` / `glyph-lg` / `glyph-md` / `glyph-sm` in the Uthmani script of the Madinah Mushaf, as Hg decided: **KFGQPC HAFS Uthmanic Script**, the King Fahd Complex font (free to use and redistribute unmodified, not to sell; keep its licence file in the app). **Amiri Quran** (open licence) is the fallback. Wrap lesson text in `QaidaText`: RTL, `locale: ar`, and no OS text scaling, so harakat never clip. Write lesson text in the Uthmani encoding that font expects (e.g. ٱ for hamzat al-wasl) so it matches the Mushaf the child will read.
- Interface in Arabic-script languages (ar, ur, fa, ps, ckb, sd, pa-Arab): **Noto Naskh Arabic**, the `-ar` styles. Line heights are 1.25 times the Latin ones for dots and harakat. Urdu may offer **Noto Nastaliq Urdu** as a setting, with line height 2.0.
- Interface in Latin and Cyrillic: **Noto Sans**, the `display` … `caption` styles. Bengali: **Noto Sans Bengali**, `body-bn`.
- Kid screens never go below `body-kid` (20px) except captions. Parent screens use `body` (17px).
- The interface honours the OS text size up to 1.5×; layouts must wrap, not clip (buttons allow 2 lines).
- Bundle every font in the app (Noto and Amiri under OFL, the KFGQPC font under its own licence): lessons must work offline. Previews on this page show Amiri Quran, since the KFGQPC font is not web-hosted. Do not use the `google_fonts` runtime fetch.

## Space, shape and size

- 4px grid: `space-1` … `space-8`. Phone side padding `space-5`; between lesson blocks `space-6`.
- Kid tap targets are at least `tap-kid` (64px); parent ones `tap-parent` (48px). Keep 8px between targets.
- Corners: `radius-lg` for kid buttons and tiles, `radius-md` for cards, `radius-xl` for sheets, `radius-pill` for bars and chips. Nothing is square-cornered.
- Depth: kid buttons get the 6px `press-depth` edge in their `-strong` colour, not a shadow. Cards use `shadow-card`. The next map node uses `shadow-glow`.
- Tablets: centre the lesson column at `content-max` (560px); the map may use the full width.

## Motion, sound and haptics

- Durations: tap 90ms, quick 180ms, standard 280ms, celebrate 700ms. Curves: `easeOutCubic` in, `easeInCubic` out, `elasticOut` only for stars landing.
- Motion explains, never decorates: a tile that was right glows, the banner rises, the palm grows. No looping background animation.
- Reduce Motion: when `MediaQuery.disableAnimationsOf` is true, show end states at once (`MdMotion.of`).
- Every state change has a sound: soft tap, rising chime (right), gentle two-note "hmm" (try again), sparkle (stars). No buzzers. A sound setting in the parent area mutes effects but never the reciter.
- Light haptic on ChunkyButton release, medium on a right answer, none on try again.

## Iconography

- Rounded line icons, 2.4px stroke, round caps and joins, drawn on a 24px grid, in the colour of the text beside them. Material Symbols Rounded matches this in Flutter (`Icons.*_rounded`).
- Core set: play/speaker, mic, check, replay, ear, lock, star, flame, shield, key, cloud-off, arrow, close.
- Mirror only directional icons (arrows, back) in RTL. Never mirror play, mic, check, star or replay.
- No faces, people, animals with faces or mascots, per the plan. The companion is a date palm (decided by Hg).
- No brand logo has been provided yet. Until then set the name in type: المدنية in Noto Naskh Arabic Bold, "Al-Madaniyyah" in Noto Sans ExtraBold.

## Accessibility

- Text meets 4.5:1 on its ground in both themes; borders, icons and the focus ring 3:1. The focus ring is a 3px solid `focus` outline 4px outside the control.
- Every glyph has a `semanticsLabel` with its name in the UI language. Feedback and the mic use live regions.
- Never rely on colour alone: every state has an icon and a sound.
- Support switch access and a keyboard in the parent area.

## Where the code is

- Flutter code (tokens, theme, locales, components, ARB setup, tests): the app at `app/` in this repo, grown from the original kit (`flutter-kit.zip`). See the Flutter section.
- Languages and how to add one: the Languages section.
