# BadgeSticker

A round sticker in the child's sticker book, earned for milestones such as "all letters", "first word" or "7 days in a row".

- **Consumer provides:** `kind`, `earned` (bool), `earnedOn` (date, shown in the parent area only), `title` from ARB.
- **Look:** 112px disc in one family colour (`gold` for Qaida milestones, `brand` for reading milestones, `sky` for habit milestones) with a soft inner disc. The centre shows Qaida text in the Qaida font or a simple line icon; no faces or characters. Not-yet stickers are dashed `line-strong` outlines with a lock, so the child sees what's next.
- **Earning:** a full-screen moment once: sticker grows in, a chime, the spoken title, then one ChunkyButton "Put it in my book". Never more than one badge moment per level.
- **Budget:** about 15 badges in version 1. Each must be reachable by practising, not by luck or speed.
