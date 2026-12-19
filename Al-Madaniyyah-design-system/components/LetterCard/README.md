# LetterCard

The Listen step: one Qaida item shown huge on a raised card while the reciter's recording plays, with a sky play button to hear it again.

- **Consumer provides:** `glyph`, optional `forms` (start, middle, end for the joined-letters world), `audio` (the reciter file), `semanticsLabel` (the letter's name).
- **Type:** `glyph-xl` (168) for one letter, `glyph-lg` (112) for syllables. Always `QaidaText`: RTL, Qaida font, `ink`, ignores OS text scaling so harakat never clip.
- **Harakat:** the font must show fatha, kasra, damma, sukun, shadda, tanween and standing fatha clearly at every size. Test each world's items in the real font before release.
- **Behaviour:** audio plays once on entry; the glyph scales from 0.92 to 1 while it plays (`standard`). The play button replays. No auto-advance: the child taps Continue.
- **Highlight (later worlds):** a syllable being read takes a `gold-soft` rounded backdrop, letter by letter, never a colour change of the glyph itself (colour on harakat is hard to see).
