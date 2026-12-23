# ChoiceTile

A square tile holding one Qaida letter, syllable or word for the Find-it step; the child taps the one the reciter said.

- **Consumer provides:** `glyph` (Arabic text), `state` (`idle`, `selected`, `correct`, `tryAgain`, `disabled`), `onTap`, `semanticsLabel` (the item's name in the UI language, for screen readers).
- **Layout:** 3 or 4 tiles, `choice-tile` (136px; 160px on tablets), `space-4` apart, in a `Wrap` centred. Order is shuffled per round, and is the same in RTL and LTR (the child matches shapes, not reading order).
- **States:** correct = solid `brand` with a check badge; try again = `coral-soft` fill, `coral-ink` border and a replay badge. The two differ in lightness (4.7:1) and in icon, so colour-blind children can tell them apart.
- **Behaviour:** a wrong tap never ends the round. The tile turns try-again, the reciter says the item the child picked and then the one to find, so the two are heard side by side, and the child taps again. When the item comes back later, the one it was mixed up with is among its choices. After 2 misses the right tile gently pulses (`celebrate` duration, off under reduced motion).
- **Glyph:** `glyph-md` in the Qaida font, never scaled by the OS text size (the tile is fixed).
- **Flutter:** `ChoiceTile`.
