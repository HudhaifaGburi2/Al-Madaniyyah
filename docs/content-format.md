# Lesson content format (version 1)

The importer turns the InDesign book into these files, and the app reads them
(tracker P0-08, P0-10). They live in `app/assets/content/`, because Flutter
only bundles files inside the app folder.

## Files

- `index.json`: `{"format": 1, "sections": ["letters.json", ...]}`, in book order.
- One file per section of the book, which becomes one world on the map.
- `strokes.json`: how each letter and joined shape is traced, drawn once each. The shapes come
  from `tools/strokes/shapes.py`; `docs/strokes-shapes-sheet.png` shows them for a teacher's check. Printed pages
  do not carry stroke order.

## A section

```json
{
  "format": 1,
  "id": "letters",
  "order": 1,
  "title": {"ar": "الحروف الهجائية"},
  "sample": false,
  "source": {"kind": "indesign", "file": "Qaida.idml", "note": "Imported 2027-01-05"},
  "pages": [
    {
      "id": "p1",
      "number": 1,
      "image": "assets/pages/letters/p1.webp",
      "size": [595, 842],
      "items": [
        {
          "id": "ba",
          "text": "ب",
          "kind": "letter",
          "names": {"en": "Ba", "ar": "باء"},
          "box": [0.62, 0.18, 0.12, 0.09],
          "audio": {"reciter-1": "assets/audio/letters/ba-1.m4a"}
        }
      ]
    }
  ]
}
```

- `format`: always `1` for this version. The app refuses other versions.
- `sample`: `true` only for stand-in content typed by hand. Imported content is `false`.
- `source`: where the section came from. `kind` is `indesign` or `sample`.
- `pages`: in book order. `number` is the printed page number. `image` is the page
  artwork exported from InDesign, for the page screen, and may be left out. `size` is
  the printed page's width and height in any unit (points from InDesign are fine): it
  gives the page its shape, so artwork is never stretched. Without it the page is A4.
- Every folder that holds page pictures or recordings (for example
  `assets/pages/letters/` and `assets/audio/letters/`) must be listed under `assets:` in
  `app/pubspec.yaml`: Flutter does not include sub-folders by itself. A missing picture
  shows a plain sunken page whose items can still be tapped.
- `levels` (page, optional): how many items each level takes, when the book groups them
  itself, such as a letter's row of shapes. The numbers must add up to the page's items.
- `items`: in book order on the page.
  - `letter` (optional): the letter this is a shape of. Items with the same name are never
    offered together in Find it, since each would be a right answer.
  - `alike` (optional): ids of items from any lesson that a child could take it for. They
    are offered first in Find it.
  - `id`: unique within the section, stable across imports. A level's stars are kept under its
    section, page and item ids, so a level whose items stay the same keeps its stars after an
    update, and a level that changed starts fresh.
  - `text`: the Arabic, in the Uthmani encoding the lesson font expects (for example ٱ for hamzat al-wasl).
  - `kind`: `letter`, `syllable`, `word` or `ayah`.
  - `names`: the item's name per interface language code. English is the fallback.
  - `box`: where the item sits on its page, as `[left, top, width, height]` fractions
    of the page (0 to 1). Page coordinates never mirror. May be left out.
  - `audio`: reciter id to recording path. May be empty until recordings are matched.

The app rejects a file with a missing field, an unknown kind, a repeated item id
or a box outside its page, and says which item is wrong.

## How the app uses it

- Each page is split into levels of at most 4 items, as even as possible, in book order.
- A level is Listen and Find it for each item, then Trace it for each letter that
  has strokes, then a review round of Find it (each item again, in a new order, at
  least 4 Find it steps in all). Say it joins when the AI ear passes its gate (tracker G-09).
- The sample's section id is `sample-letters`; a real import must never use it.
- Find it offers the item and two others, taken first from the same level, then the
  same page, then the section.

## strokes.json

```json
{"letters": {"ب": {"strokes": [[[0.82, 0.38], [0.5, 0.63], [0.18, 0.4]]], "dots": [[0.5, 0.8]]}}}
```

Points are `[x, y]` in a 0 to 1 square, y down. Strokes are in real writing order
(right to left, top to bottom); the child traces them first, then taps the dots.
A teacher checks every letter's order before release (tracker P0-14).
