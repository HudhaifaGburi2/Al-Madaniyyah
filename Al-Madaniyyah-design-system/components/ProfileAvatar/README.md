# ProfileAvatar

A child's picture in the parent area and on the profile switcher. Added for the parent area (tracker P1-11).

- **What it shows:** one of 8 shapes from nature and the book: star, moon, leaf, drop, sun, book, flower, mountain. Never a face, a person or a mascot (guardrail G-16).
- **Colour:** the shape sits on a soft disc that cycles through `gold-soft`, `sky-soft`, `brand-soft` and `coral-soft`. The shape is drawn in the matching strong ink.
- **Size:** at least `tap-parent` (48px) wherever it can be tapped.
- **Label:** it always carries a label, such as "Star" or "Picture: Star", from the ARB `avatarName`.
- **Use:** parent screens only. Kid screens show progress, not profiles.
- **Code:** `app/lib/design/components/profile_avatar.dart`.
