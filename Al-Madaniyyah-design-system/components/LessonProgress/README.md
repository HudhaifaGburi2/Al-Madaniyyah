# LessonProgress

The top bar of a level: a close button and a pill bar showing how many of the 8 to 10 steps are done.

- **Consumer provides:** `done` and `total` steps, `onClose`.
- **Look:** 16px `radius-pill` track in `surface-sunken`, fill in `brand`. No numbers, no timer, no hearts or lives: progress is never taken away.
- **Direction:** fills from the start edge of the UI language (`LinearProgressIndicator` does this when inside the right `Directionality`). The close button sits at the start edge.
- **Close:** asks "Stop this level?" with a neutral and a brand ChunkyButton; progress inside a level is kept for 24 hours.
- **Motion:** fill grows over `quick` per step.
