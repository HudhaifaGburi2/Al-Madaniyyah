# BookPage

The real printed page from the book, so the child can look at the pages as well as play levels (decided by Hg). The child taps any item on the page to hear it and pinches to zoom.

- **Consumer provides:** `page` (its items, each with a `box` on the page, and the page `size`), `image` (the page artwork exported from InDesign), `onItemTap` (plays the reciter).
- **Look:** the page on a `surface-raised` card, `radius-md`, `shadow-card`, in the page's own shape (from `size`, A4 if unknown). Items have no visible frame until tapped; the item being read takes a `gold-soft` rounded backdrop (`radius-sm`), never a colour change of the glyph (colour on harakat is hard to see).
- **Direction:** the page never mirrors: it looks the same in every UI language. Pages turn in book order, right to left, in every UI language.
- **Zoom:** while a page is zoomed in, one finger moves the page and pages do not turn; pinching back out to the whole page turns them again.
- **Missing picture:** if a page's artwork cannot be loaded, the page shows as a plain `surface-sunken` page in its shape and its items can still be tapped.
- **Before the artwork arrives:** the page's items are shown as Qaida text in book order (right to left), each a tap target. No stand-in artwork.
- **Size:** every item is a button with its name for screen readers. On a phone small items are under 64px; zoom (up to 4×) is how a child reaches them.
- **Where:** the page screen, opened from the sky book button on each world's band on the map.
- **Flutter:** `BookPageView` in `app/lib/design/components/book_page.dart`.
