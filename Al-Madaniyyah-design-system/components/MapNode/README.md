# MapNode

> Replaced on 2026-12-23 (tracker D-19, D-20) by the hill of gates and `LetterTile`. Kept for its history; the look now follows docs/MOBILE_DESIGN_SYSTEM.md.

One level on the lesson path map. Each Qaida lesson is a "world" (a stretch of path with its own soft background tint); each world holds several MapNodes.

- **Consumer provides:** `index` (shown in the locale's digits), `state` (`done`, `current`, `open`, `locked`), `stars` (0–3, done only), `onTap`.
- **Look:** `map-node` (88px) circle. Current = `brand` with the 6px press edge and `shadow-glow`; done = `brand-soft` with a `brand` ring and stars below; locked = `locked` with a lock icon.
- **The path:** a winding 12px `radius-pill` track in `surface-sunken`, done stretches in `brand-soft`. Nodes zig-zag across the column, `space-7` apart. The map scrolls up from the bottom: the child climbs toward Quran reading.
- **Direction:** the path order does not mirror; only labels follow RTL/LTR. The world title band uses the UI language and shows the Arabic lesson name too ("Lesson 4 · الحركات").
- **On open:** the map auto-scrolls to the current node and it pulses once (off under reduced motion). Tapping a locked node plays a short voice line ("Finish the glowing one first"), no dialog.
- **Practise (P1-23, C-47):** when smart review has items due, a sky round button with an ear sits at the end of the map's top row, before the parent lock; it starts the child's own practice. At large text the streak chip shrinks to the room left so the row never runs off screen.
