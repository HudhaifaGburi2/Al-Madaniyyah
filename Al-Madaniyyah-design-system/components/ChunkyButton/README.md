# ChunkyButton

The one big action on a kid screen: a solid block in `brand`, `sky`, `gold` or neutral with a darker bottom edge (`press-depth`, 6px) that sinks to 0 when pressed.

- **Consumer provides:** `label` (from ARB, max 2 lines), optional leading `icon`, `onPressed`, `tone`, `expand` (full width by default on phones).
- **Tones:** `brand` = go forward; `sky` = anything about sound (Listen again); `gold` = collecting a reward; `neutral` = secondary choice. Never two brand buttons on one screen.
- **Sizes:** min height `tap-kid` (64) plus the edge; `radius-lg`; label style `label` / `label-ar`.
- **Feedback:** light haptic and a soft tap sound on release, not on press. Press animation `tap` (90ms); none under reduced motion.
- **RTL:** directional icons (arrows, back) mirror; play, mic, star and check never mirror.
- **Flutter:** `ChunkyButton` in `lib/design/components/md_components.dart`.
- **Don't:** put a parent-only action (settings, links out of the app, deleting progress) in a kid ChunkyButton. Those live behind the ParentGate. The app is fully free: there is no buy or upgrade button anywhere.
