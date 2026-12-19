# FeedbackBanner

A bottom sheet that rises after every answer with one short message, an icon and one action button.

- **Consumer provides:** `kind` (`right`, `tryAgain`, `couldntHear`), `message` and `actionLabel` from ARB, `onAction`.
- **Colours:** right = `brand-soft` with `brand-strong` text; try again = `coral-soft` with `coral-ink`; couldn't hear = `gold-soft` with `gold-ink`. Top corners `radius-xl`.
- **Voice first:** the message is always spoken in the UI language at the same moment (voice prompt files, see Languages). Keep messages under 8 words for kids.
- **Tone:** never "wrong", "no" or a buzzer. Try-again copy praises the effort and points to the model: "Close! Listen again and try once more."
- **Motion:** slides up over `standard` (280ms, `enter` curve); appears in place under reduced motion. A right answer adds a short sparkle of gold stars on the tile, never confetti across the screen.
- **Flutter:** `FeedbackBanner`.
