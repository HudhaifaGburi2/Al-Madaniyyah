# TracePad

The Trace-it step for the letters worlds: the child draws the letter with a finger over a dotted guide.

- **Consumer provides:** `strokes` (ordered paths for the letter, with direction), `dots` (positions of the letter's dots), `onComplete`.
- **Look:** 280px square (fills the column on tablets up to 400px) in `surface-sunken`, `radius-xl`. Guide is a dotted `line-strong` stroke; the child's ink is a thick `brand` stroke; the start of each stroke is a `sky` dot that pulses a few times, then rests; once the strokes are done, the dots still to tap pulse the same way (never under reduced motion).
- **Direction:** strokes run in real Arabic writing order (right to left, top to bottom), whatever the UI language.
- **Forgiving:** accept the trace when 80% of the guide is covered within 28px. No score, no fail state; after 2 tries a hand-shaped hint (a moving sky dot) shows the path. Then dots are tapped on last.
- **Flutter:** a `CustomPainter` with `GestureDetector.onPan*`; keep it in its own `RepaintBoundary`.
