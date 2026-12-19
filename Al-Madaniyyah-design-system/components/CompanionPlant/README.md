# CompanionPlant

The child's companion: a small date palm in a pot that grows one stage per finished world, instead of a character with a face (the plan asks for no faces).

- **Consumer provides:** `stage` (0–4 in version 1, more as content grows), `justGrew` (bool, plays the grow moment once).
- **Look:** flat shapes only, all from tokens: pot `coral`, soil `coral-ink`, leaves `brand` and `brand-strong`, trunk `gold-ink`, dates `gold`. Draw it as a vector (Flutter `CustomPainter` or Rive/SVG), never a bitmap, so it stays sharp and themable.
- **Where:** bottom corner of the map (start edge), on the level-complete screen, and in the parent area's summary.
- **Behaviour:** tapping it plays a gentle rustle and a voice line of encouragement in the UI language. It sways slightly at rest (off under reduced motion). It never asks for anything, never sulks, and never shrinks.
- **Decided (Hg):** the date palm, a nod to Madinah's palms.
