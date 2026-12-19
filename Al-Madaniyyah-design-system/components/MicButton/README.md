# MicButton

The round microphone for the Say-it step: the child taps once, speaks for 1 to 3 seconds, and the AI ear answers.

- **Consumer provides:** `state` from the recorder and the server check, `onPressed`, `semanticsLabel` (ARB `micHint`).
- **States and colours:** `idle` sky · `listening` coral with a live level meter · `checking` white with sky dots (show for at least 400ms so it never flickers) · `right` brand · `tryAgain` coral-soft with replay · `couldntHear` gold-soft with an ear · `offline` locked with a cloud. Each state also has a sound and a spoken line; colour is never the only cue.
- **Size:** `mic-button` (128px) inside a 16px ring, centred below the glyph. One mic per screen.
- **Tap, not hold:** small children can't hold and speak at once. Recording stops by itself after 3 seconds of audio or 1 second of silence.
- **Honest feedback:** only the server's "right" shows `right`. If the check fails or times out (4s), show `couldntHear`, never a guess. Offline shows `offline` and the step becomes "listen and repeat" with the reciter, as the plan says.
- **Privacy:** the mic only records while `listening`. No recording starts by itself.
- **Flutter:** `MicButton` (enum `MicState`).
