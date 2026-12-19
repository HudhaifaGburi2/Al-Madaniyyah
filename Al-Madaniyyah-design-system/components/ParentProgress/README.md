# ParentProgress

The parent area's main card: the weekly summary sentence and a row per Qaida item with its mastery tag.

- **Consumer provides:** `summary` (the weekly text written by the small language model in the parent's language), `items` (glyph, name in the UI language, status: `mastered`, `practise`, `new`, plus the confusion pair when known).
- **Look:** `radius-md` card on `surface-raised` with a `line` hairline; 48px rows; glyph tiles in the Qaida font on `surface-sunken`. Tags always carry a word ("Mastered", "Practise", "New"), not just colour.
- **Tone:** facts and one suggestion. No grades, no comparing with other children.
- **Privacy:** shows only progress numbers. No recordings are kept, so there is nothing to play back; say so in a one-line note under the card.
- **Theme:** follows the system theme (light or dark). Text `body` and `caption`.
