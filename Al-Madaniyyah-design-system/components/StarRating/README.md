# StarRating

Three stars shown at the end of a level, the middle one larger. Stars count accuracy across the level, never speed.

- **Consumer provides:** `earned` (1–3; finishing a level always gives at least 1).
- **Rule of thumb:** 3 = first-try right on 90% of steps or more, 2 = 70% or more, 1 = finished. A replay can raise stars, never lower them.
- **Look:** earned in `gold` with a `gold-ink` outline; not earned in `surface-sunken` with a `line-strong` outline (not just faded). Label for screen readers: "2 of 3 stars" in the UI language and digits.
- **Celebration:** stars drop in one by one (`celebrate`, 700ms each, `bounce`), each with a rising chime. Under reduced motion all appear at once with one chime.
- **Flutter:** `StarRow`.
