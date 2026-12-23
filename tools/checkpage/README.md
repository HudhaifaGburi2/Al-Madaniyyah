# Check page: the teacher's sign-off for an imported section

Tracker P0-11 (mitigates R-06). From an imported section file and its page pictures, this
writes a folder the teacher opens in a browser or prints. For each book page it shows:

- the page picture, with each item's box outlined and numbered;
- beside it, a row per item: the item large in the app's lesson font (Amiri Quran, right
  to left), the same spot cropped from the book page next to it (so a harakah that sits
  differently shows up, R-06), its Unicode code points, id, kind and where its box came
  from (PDF exact, IDML frame, or IDML cell estimate), an OK box and a field for the change;
- a sign-off block: teacher's name, date, "all right" or "needs changes", and notes.

It also lists, at the top, everything the import left out and any R-05 findings, because
the teacher must also see what is *missing*. A synthetic test section carries a red
"do not sign" banner.

## Making it

With the importer's venv (see `tools/importer/README.md`), from the repo root:

```sh
python -m checkpage app/assets/content/letters.json \
    --report tools/importer/reports/letters.report.json
```

- The app folder is taken from the section file's place (`<app>/assets/content/`), or set
  `--app-root`. Page pictures are copied from there.
- The report defaults to `tools/importer/reports/<id>.report.json`. Without it, box sources
  and left-out items are not shown.
- The font defaults to `<app>/assets/fonts/AmiriQuran-Regular.ttf`, which is copied with its
  OFL licence. When the KFGQPC font arrives (IN-09), pass `--font` to check in that font.
- The output goes to `tools/checkpage/out/<id>/` (gitignored), or `--out`.

The folder (`index.html`, `pages/`, `fonts/`) uses only relative paths. Zip it and send it.
It works offline, and nothing in it calls the network.

## What the teacher does

1. Open `index.html`. For each page, compare every numbered box with its row: the letters,
   every harakah and its position, and the kind.
2. Tick OK, or write the change in the row.
3. Sign the page at the bottom, with name, date, and "all right" or "needs changes" plus notes.
4. Print it, or fill it in and save it as PDF from the browser's print dialog, and send it
   back. Each book page starts a new sheet, with the picture beside its items. The sign-off
   comes after the items, and a page with many items runs onto a second sheet. The file asks
   the browser to print its colours (crops, numbers). If the crops come out blank, tick
   "Background graphics" in the print dialog.

Changes go back into the section file (or the InDesign file, then re-import). A page is
done when its sign-off says "all right". The signed PDF is the evidence for P0-12.

## Tests

```sh
cd tools/checkpage && ../importer/.venv/bin/python -m pytest
```

They import the synthetic package into a scratch folder, write the check page and check
that every item appears with its id, text, kind and box, that every referenced file exists
in the output folder by a relative path, that text is HTML-escaped, and that left-out and
R-05 items are shown. The screen and print layouts were checked by eye in Chrome (headless)
on the synthetic section. Other browsers were not checked. How a teacher finds the page
needs the teacher.
