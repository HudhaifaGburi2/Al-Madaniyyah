# Importer: InDesign Package to lesson content

Turns the book's InDesign Package into the files the app reads
(`docs/content-format.md`): one section file, an updated `index.json`, a picture of
each page, and an import report. Tracker P0-10, risks R-05 and R-06.

**Status.** Built and tested on synthetic packages only (see Tests). It has not yet
seen the real book (IN-01). Run `--inspect` on the real package first and expect
to adjust the rules once.

## 1. For Hg: making the package

In InDesign, with the book (or one section of it) open:

1. Accept or reject every tracked change (Edit > Track Changes). Deleted text that is
   still tracked is left out, and the report notes it.
2. Check that the Arabic is live text: click into a letter with the Type tool. If you
   cannot, the page is outlines or a picture (R-05). The importer lists those pages,
   and their items are typed by hand.
3. File > Package... > Package. In the options, tick:
   - Copy Fonts and Copy Linked Graphics
   - **Include IDML**
   - **Include PDF (Print)**, with the `[High Quality Print]` preset. Export single
     pages, not spreads. Bleed and crop marks do no harm, because the importer uses
     the PDF's trim box.
4. Send the whole package folder. The importer needs the `.idml` and the `.pdf` from
   it. Do not commit the `Document fonts` folder until the fonts' licences are confirmed
   (IN-09).

## 2. Setup (once)

Python 3.11 and `pdftoppm` (poppler-utils) are needed. From `tools/importer`:

```sh
uv venv .venv --python 3.11
uv pip install --python .venv/bin/python --require-hashes -r requirements-dev.txt
uv pip install --python .venv/bin/python --no-deps -e . -e ../checkpage
```

Plain `python3.11 -m venv .venv`, then `.venv/bin/pip install --require-hashes -r requirements-dev.txt`
and `.venv/bin/pip install --no-deps -e . -e ../checkpage`, works too. Every download is checked
against its pinned hash; the two local packages go in on their own, since pip does not hash
folders. `requirements.txt` holds what the importer needs to run; `requirements-dev.txt` adds
the tests and the fixture generator. Both are compiled from `requirements*.in` with
`uv pip compile --generate-hashes` (the command is at the top of each `.in` file). All of it is MIT, BSD, Apache or HPND
licensed. PyMuPDF (AGPL) is not used. `.venv/` is gitignored.

## 3. Running it

From the repo root, with `tools/importer/.venv/bin` on your PATH or written out:

```sh
# What is in the package: pages, frames, stories, styles, fonts, tables, skipped objects.
python -m importer path/to/package --inspect

# A trial: writes only the report.
python -m importer path/to/package --section-id letters --order 1 \
    --title-ar "الحروف الهجائية" --config my-rules.toml --dry-run

# The import.
python -m importer path/to/package --section-id letters --order 1 \
    --title-ar "الحروف الهجائية" --config my-rules.toml --out app/assets/content
```

It writes:

- `app/assets/content/letters.json`, the section, in the format of `docs/content-format.md`.
- `app/assets/content/index.json`, with `letters.json` added in book order. Other
  sections are never removed or reordered, and a file already listed keeps its place.
- `app/assets/pages/letters/p<number>.webp`, the page pictures.
- `tools/importer/reports/letters.report.md` (for people) and `letters.report.json` (for
  the check page).

The report tells you if `app/pubspec.yaml` lacks `- assets/pages/letters/`. Flutter does
not bundle sub-folders by itself, so add that line by hand.

| Option | Meaning |
|---|---|
| `--section-id` | Section id and file name. `sample-letters` is refused. |
| `--order` | The section's place in the book (1 = first). |
| `--title-ar` | The Arabic title as printed. Required; never guessed. |
| `--out` | Content folder. The app folder is taken as two levels above it, or set `--app-root`. |
| `--pages 3-14` | Import only these document pages (positions in the IDML, 1-based). Use this when one IDML holds the whole book. |
| `--config` | TOML rules (see `examples/importer.toml`). |
| `--split` | Default split rule: `frame`, `paragraph` or `token`. Overrides the config. |
| `--no-pdf` / `--no-images` | Ignore the PDF / do not render pictures. |
| `--image-width`, `--image-quality` | Picture size, default 1600 px wide at WebP quality 80. |
| `--names-from FILE` | Copy item names from another section where the text is identical (e.g. the sample's letter names). |
| `--date` | Date for the source note, so a re-run gives identical files. |
| `--strict` | Write nothing if anything was left out, any R-05 finding exists or any box did not come from the PDF (no PDF, a PDF that could not be used, or a frame it did not match). |
| `--dry-run` | Write only the report. |

Exit codes: 0 written, 1 could not run, 2 refused (validation) or a wrong command line, 3 refused by `--strict`.

## 4. The rules

### Pages

Pages come in the IDML's order (designmap spreads, then pages within a spread). A page's
`number` is its InDesign page name. If the name is not a whole number, the page's position
is used and the report says so. The page id is `p<number>`, and `size` is the page in
points. Master pages, hidden or non-printing items, hidden layers and the pasteboard are
skipped and counted. A page left with no items is left out and listed.

### Splitting text into items

- `frame` (default): one item per text frame, and one per table cell.
- `paragraph`: one item per paragraph of a frame or cell.
- `token`: one item per run of text between spaces, tabs or line breaks.

A table's cells are always separate items. A style rule can set the split for paragraphs
in a given paragraph style, so one book can mix rules. A story threaded over frames on one
page is treated as one frame. A story threaded over several pages is left out and listed,
because the IDML does not record which text lands on which page. Text in anchored frames,
footnotes and notes is left out and listed.

### Kinds

The format doc names the kinds but does not define them. These rules are the importer's
own and need the teacher's confirmation:

| Kind | Rule |
|---|---|
| letter | Exactly one base letter, no harakat. A tatweel for a joined form (بـ ـبـ ـب) is allowed. |
| syllable | Exactly one base letter carrying harakat, tanwin, shadda, sukun or a Quranic mark. |
| word | Two or more base letters, no space. |
| ayah | Only when a style rule says so. |

One letter with a harakah followed by a madd letter (بَا بُو بِي) could be a syllable or a
word. The `[classify] madd` setting decides; its default `ask` leaves such items out and
lists them. A style rule's `kind` wins, but is still checked (a "letter" with three letters
is refused). Anything else is **left out and listed with the reason, never guessed**: no
Arabic letter, digits or an end-of-ayah sign without an ayah rule, several words in one
item, or other characters.

Item text is stored exactly as the IDML has it. No Unicode normalisation is applied,
because NFC would reorder shadda and harakah, and tatweel and ZWJ select letter forms.

### Item ids (stable across re-imports)

`<page id>-<readable name of the text>`, with `-2`, `-3`... for repeats of the same text
on the same page, in reading order. Examples: `p1-ba`, `p1-ba-fatha`, `p2-ba-2`. Text
longer than 40 characters ends in a short hash of the text. So:

- Moving frames, re-exporting or recreating frames (new IDML object ids) keeps every id.
  The tests check this.
- Changing an item's text changes its id. That level starts fresh, as the format doc wants.
- Inserting a page renumbers the pages after it, which changes their ids. Their stars
  start fresh too.

On a re-import, `names` and `audio` of items whose id and text are unchanged are carried
over from the existing section file. The report lists new and vanished ids.

### Reading order

Frames are banded into rows: two frames share a row when they overlap vertically by at
least half the shorter one, so a frame a point higher stays in its row. Rows run top to
bottom and each row runs right to left. Inside a frame, text keeps its story order. Table
cells go row by row, right to left.

### Boxes

`box` is `[left, top, width, height]` as fractions of the page's trim box.

- **From the PDF** (`pdf`, preferred). The glyphs drawn inside each frame are grouped into
  clusters (glyphs that touch on one line). The clusters are read in reading order and
  handed to the frame's items. An item takes clusters until their base letters, compared
  as a multiset, equal its own. This makes visual glyph order, presentation forms and
  dropped harakat harmless. If anything does not add up (other letters, letters missing
  or extra, glyphs with no Unicode mapping), the whole frame falls back to the IDML and
  the report says why. A box is the glyphs' advance width by the font's Ascent-to-Descent
  height: a little larger than the ink, and an unusually high harakah may poke out.
- **From the IDML.** `idml-frame` is the frame's bounds; several items sharing a frame get
  the same box and are flagged. `idml-cell` is an **estimate**: the IDML stores only column
  widths and row heights, so the table is assumed to sit at the top of its frame, at the
  right edge for a right-to-left table.

The PDF is used only if it has the same number of pages as the IDML and each page has the
same size (within 1.5 pt). A box that runs past the page edge is cut to it and noted; one
wholly off the page is left out. The box source of every item is in the report and on the
check page. It is not in the section file, which keeps to the format.

### Page pictures

Each PDF page's trim box is rendered with `pdftoppm` and saved as WebP, 1600 px wide at
quality 80. A phone shows a page about 1080 to 1290 px wide, so this is sharp at full width
and zoomed in a little. The synthetic test pages are about 20 KB each; measure the real,
illustrated pages once they arrive. The pictures cover the same rectangle as the boxes, so they line up.

### R-05: Arabic that is not real text

Never imported, always listed:

- Private-use code points (symbol or old non-Unicode fonts).
- Arabic presentation forms (U+FB50 to U+FDFF, U+FE70 to U+FEFE): pre-shaped glyph codes.
- Latin or Latin-1 codes in a font whose name looks Arabic (old fonts that draw Arabic on
  Latin codes), or Latin and Arabic mixed in one item.
- Control or replacement characters.
- Pages with no live Arabic but with placed pictures or complex vector shapes (possible
  outlines), and Arabic letters in the PDF outside every IDML text frame (placed artwork).
  Pictures and complex shapes on a page that does have live text are only noted on that
  page, because they are usually decoration. The teacher still sees the whole page.

Text on master pages (running heads, page numbers) is not imported, and the R-05 check
expects it in the PDF.

The remedy (R-05) is to type those items once from the PDF and have the teacher check them.

### R-06: harakat InDesign moved

InDesign can place harakat itself (`DiacriticPosition`, `XOffsetDiacritic`,
`YOffsetDiacritic` in a style or on the text) instead of where the font puts them. The app
always uses the font, so an item with such settings gets a note in the report and on the
check page, where the teacher compares the app's rendering with the book's.

### Validation

Before writing, the section is checked against the rules `app/lib/content/model.dart`
applies: format 1, non-empty ids, texts and Arabic title, known kinds, unique item ids,
whole page numbers, `size` and `box` shapes, boxes inside the page. The import's own rules
are checked too: not the sample's id, `sample: false`, source kind `indesign`, unique page
ids, at least one item, and every page picture present. If anything fails, nothing is
written to the app and the report lists the errors. `importer/validate.py` must follow
`model.dart` if that changes.

## 5. Reading the report

`reports/<id>.report.md` has a summary, the R-05 list, and for each page a table of items
(id, text, kind, the rule that decided the kind, box, box source, style, notes) followed
by what was left out and why.

1. Fix what can be fixed in InDesign (live text, tracked changes, threaded stories across
   pages), or add style rules: `ignore` for headings and instructions, a `split` or `kind`
   for rows of letters or ayat. Then import again.
2. Items that cannot come from the file (R-05) are typed by hand into the section file
   and listed for the teacher.
3. Make the check page (`tools/checkpage/README.md`) and give it to the teacher.
   Nothing reaches children before the teacher signs it (P0-12).

## 6. Tests

```sh
cd tools/importer && .venv/bin/python -m pytest
cd tools/checkpage && ../importer/.venv/bin/python -m pytest
```

The real package has not arrived, so the tests run on **synthetic** packages generated by
`tests/fixtures/make_fixtures.py`. They are not book content, and each carries
`SYNTHETIC-FIXTURE.txt`; the importer refuses to write such a package into an app folder.
`synthetic-package/` is a 2-page IDML with letters, syllables, words, a grouped and scaled
frame, a right-to-left table, token and paragraph frames, repeats, hidden and pasteboard
frames, and a matching PDF with bleed whose text reads back as presentation forms in
visual order. `synthetic-r05/` holds legacy text and a picture-only page. Regenerate them
with `.venv/bin/python tests/fixtures/make_fixtures.py --expected`. The output is identical
byte for byte.

`tests/fixtures/expected/section.json` is the importer's output for the synthetic package.
A Flutter test can parse it with the app's own `Section.fromJson` to prove the two sides
agree.

**What the tests do not prove.** The fixtures and the parser come from one reading of
IDML, so the tests show the importer is consistent with itself. The reader was also run on
five IDML files exported by real InDesign (from an open-source IDML project's test suite,
in Latin script). It read their pages in order with frames inside the page, a 5 x 6 table
with the right `column:row` cells, a threaded story, groups, hidden items, a placed image,
and fonts and diacritic settings through style inheritance. Group scaling, inset order,
right-to-left tables, tracked changes and the page-number marker were seen only in the
synthetic files. Only the real package can settle these:

- whether the Arabic is live Unicode text, and in which font (Q-01, R-05);
- whether real InDesign PDFs give usable Unicode for each glyph, and so how many frames get
  exact PDF boxes;
- whether column 0 of a right-to-left table is the rightmost one (assumed);
- the page order of a right-to-left book: pages are taken in the IDML's order and paired
  with PDF pages by position. If a page's frames match none of its PDF page's text, the
  report says so, which is the sign of a mix-up;
- the book's layout (frames, tables, styles), which sets the split and style rules;
- page names and how a section maps to page ranges;
- whether the kind rules match how the teacher names letters, syllables and words.
