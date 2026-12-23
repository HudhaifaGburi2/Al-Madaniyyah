"""Writes the drawing guides for the letter shapes of Bab 1, lessons 2 to 5.

Each family of shapes (ـبـ ـتـ ـثـ ـنـ ـيـ share one body) has its writing order
below, as points in tenths of the picture that glyphs.render() makes of the
family's first member. The line itself is found on the glyph. Run from the repo root:

    python tools/strokes/shapes.py [contact-sheet.png]

A teacher must check the order (docs/strokes-shapes-sheet.png) before release.
"""
import json
import sys

import numpy as np

import glyphs as g

T = "ـ"
FILE = g.FONT.parents[1] / "content/strokes.json"

# (the member the points were read from, every member, strokes)
FAMILIES = [
    ("بـ", "بـ تـ ثـ نـ يـ ئـ", ["5.65,3.75 5.7,4.5 4.3,4.85"]),
    ("حـ", "جـ حـ خـ", ["4.1,4.65 4.7,4.45 5.6,4.85 7,4.75 5.6,4.9 3.2,5.55"]),
    ("سـ", "سـ شـ", ["6.7,4.3 6.6,5 6,4.95 6,4.5 6,4.95 5.7,5.15 4.95,5.15 5.05,4.75 4.9,5.2 3.4,5.4"]),
    ("صـ", "صـ ضـ", ["5.1,5.2 6.4,4.35 6.9,4.7 6.2,5.3 5.1,5.3 4.5,4.9 4.45,4.65 4.5,4.9 3.1,5.2"]),
    ("طـ", "طـ ظـ", ["4.9,6.1 6.2,5.45 6.6,5.7 5.8,6.35 4.8,6.5 3.4,6.5", "4.9,3.3 4.95,5.9"]),
    ("عـ", "عـ غـ", ["6,4.45 5.5,4.2 4.8,4.8 5,5.35 6.5,4.7 5,5.35 3.6,5.7"]),
    ("فـ", "فـ قـ", ["5.7,5.25 5.3,5.5 5.1,5.1 5.5,4.8 5.75,5.2 6,5.5 5.6,6.1 4.1,6.2"]),
    ("كـ", "كـ", ["6.95,3.2 4.6,4.5 4.3,4.85 5.4,6 4.8,6.65 3.2,6.6"]),
    ("لـ", "لـ", ["5.45,3.3 5.7,5.8 4.4,6.5"]),
    ("مـ", "مـ", ["5.4,5 5.6,4.55 5.9,4.35 6.1,4.7 5.9,5.1 5.4,5 4.9,5.5 3.9,5.55"]),
    ("هـ", "هـ", ["5,4.4 5.35,4.3 6,4.8 6.35,5.3 6,5.6 5.4,5.4 4.9,5.1 5.45,4.5 5.6,5 5.35,5.4 5.05,5.4 3.7,5.75"]),
    ("ـبـ", "ـبـ ـتـ ـثـ ـنـ ـيـ ـئـ", ["6.5,4.5 5.2,4.35 5.2,4.05 5.2,4.35 3.5,4.55"]),
    ("ـحـ", "ـجـ ـحـ ـخـ", ["7.4,5.4 5.8,5.4 5.75,4.95", "3.5,4.75 4.1,4.4 4.9,4.85 6.4,4.75 4.9,4.9 2.6,5.5"]),
    ("ـسـ", "ـسـ ـشـ", ["7.3,5.15 5.95,4.9 5.9,4.6 5.9,4.9 5.1,5.1 5.25,4.6 5.1,5.1 4.2,5.1 4.3,4.7 4.2,5.1 2.7,5.2"]),
    ("ـصـ", "ـصـ ـضـ", ["7.7,5.3 6.1,5.2 4.6,5.35 5.2,4.6 6,4.25 6.4,4.6 6.1,5.15 4.5,5.35 3.8,5 3.75,4.8 3.8,5 2.4,5.35"]),
    ("ـطـ", "ـطـ ـظـ", ["7.3,6.5 5.5,6.4 4.1,6.5 4.2,6 5.4,5.45 5.8,5.7 5.4,6.4 2.8,6.5", "4.05,3.2 4.15,5.9"]),
    ("ـعـ", "ـعـ ـغـ", ["6.7,5.4 5,4.85 4.3,4.7 5.4,4.7 5,4.85 3.3,5.4"]),
    ("ـفـ", "ـفـ ـقـ", ["6.7,6.3 5.2,6.1 5.6,5.3 5.4,4.9 4.8,5.5 4.9,6.1 3.3,6.35"]),
    ("ـكـ", "ـكـ", ["7.4,6.7 5,5.8 4.85,6.2 2.7,6.7", "6.3,3 3.8,4.9 4.8,5.75"]),
    ("ـلـ", "ـلـ", ["6.4,6.4 5.05,5.9 5,3.3 5,5.9 3.6,6.45"]),
    ("ـمـ", "ـمـ", ["6.9,5.3 5.3,5.2 5,4.55 4.6,5 5.1,5.35 4.6,5.05 3,5.3"]),
    ("ـهـ", "ـهـ", ["6.8,5 4.9,5.1 4.8,4.7 5.3,3.9 5.4,4.2 4.8,5 4.7,5.6 5.1,6.2 5.5,6 5.3,5.4 4.9,5.1 3.2,5.1"]),
    ("ـا", "ـا ـأ ـإ ـآ", ["5.8,6.5 4.5,6.4 4.2,3.3"]),
    ("ـب", "ـب ـت ـث", ["7.4,4.7 6.1,4.6 6.1,4.25 6.1,4.6 4,5.1 2.6,4.5 2.8,3.7"]),
    ("ـه", "ـه ـة", ["6.1,5.8 4.8,5.4 4.65,3.95 4.6,4.6 3.9,5.2 4.1,5.45 4.7,5.3"]),
    ("ة", "ة", ["5,4.9 5.1,5.3 4.5,5.7 4.6,6.2 5,6.3 5.5,5.9 5.1,5.3"]),
    ("ـح", "ـج ـح ـخ", ["6.9,4.1 5.1,4.1 4.95,3.6", "3.2,3.55 3.6,3.3 4.7,3.4 5.8,3.2 4.6,3.45 3.2,5.4 4.9,6.7 6.5,6.4"]),
    ("ـد", "ـد ـذ", ["6.3,6 5.2,5.6 4.9,3.8 5.1,5.4 4.5,5.9 3.6,5.6"]),
    ("ـر", "ـر ـز", ["6.4,4.4 5.3,4.4 5.2,4.05 5.3,4.5 4.8,5.6 3.5,5.8"]),
    ("ـس", "ـس ـش", ["7.9,4.35 6.9,4.35 6.4,3.8 6.2,4.2 5.6,4.3 5.7,3.8 5.6,4.3 4.7,4.45 4.5,3.95 4.65,4.5 3.2,6.1 2.1,5.2 2.3,4.4"]),
    ("ـص", "ـص ـض", ["8.1,4.9 6.6,4.7 5.2,4.75 5.2,4.6 6.5,3.75 6.8,4.2 6.5,4.65 4.4,4.75 4.2,4.1 4.35,4.8 2.7,6.3 1.8,5.4 2.1,4.5"]),
    ("ـط", "ـط ـظ", ["7.1,6.6 5.4,6.5 4,6.6 4.2,6 5.4,5.5 5.7,5.8 5.4,6.5 4,6.65 2.8,6.4", "4.1,3.1 4.2,6"]),
    ("ـع", "ـع ـغ", ["6.4,4.05 5,4 4.6,3.5 4,3.4 4.9,3.35 4.6,3.55 3.4,5.3 5,6.85 6.6,6.6"]),
    ("ـف", "ـف", ["7.7,5.85 6.1,5.8 6.3,5.1 6.1,4.6 5.6,5.3 5.8,5.75 4,6.3 2.2,5.7 2.5,5.1"]),
    ("ـق", "ـق", ["6.7,5.15 5.5,5.2 5,5.1 5,4.8 5.25,4.6 5.5,5.2 5.5,5.6 4,6.45 3.2,5.7 3.5,4.9"]),
    ("ـك", "ـك", ["7.2,6.4 5.9,5.9 5.7,3.2 5.8,5.7 4,6.6 2.6,6 2.9,5.3"]),
    ("ـل", "ـل", ["6.7,5.4 5.4,5.2 5.1,2.6 5.3,5.2 5.2,6.5 4,7.2 3.2,6.5 3.5,5.5"]),
    ("ـم", "ـم", ["6.5,3.8 4.5,3.7 4.5,4.5 4.4,3.6 3.5,4.2 3.7,6.9"]),
    ("ـن", "ـن", ["6.7,4.8 5.55,4.85 5.45,4.4 5.5,5 4,6.5 3.2,5.9 3.5,4.9"]),
    ("ـو", "ـو ـؤ", ["6.4,4.6 5.4,4.6 4.8,4.5 4.7,4.2 5,4 5.3,4.5 5,5.4 3.5,5.9"]),
    ("ـي", "ـي ـى ـئ", ["6.6,3.5 5.1,4 6,4.3 4.3,5.3 3.2,4.5 3.5,3.4"]),
    ("أ", "أ إ آ", ["4.95,4.1 5.1,7.4"]),
    ("ؤ", "ؤ", ["5.9,5.5 5.4,5.6 5.2,5.3 5.5,4.95 5.85,5.3 5.9,5.7 5.1,6.9 4.1,7"]),
    ("ى", "ى ئ", ["6.5,3.9 6.2,3.8 5.2,4.9 6.4,5.4 4.7,6.3 3.5,5.5 3.9,4.3"]),
    ("ء", "ء", ["5.05,4.65 4.9,4.45 4.5,4.9 4.9,5.2 5.6,4.95 4.9,5.25 4.6,5.7"]),
]
HAMZA = next(f for f in FAMILIES if f[0] == "ء")
MADDA = ("آ", "", ["6,2.8 4.2,3.1"])
KAF_MARK = ("ـك", "", ["4.5,3.9 4,4.4 4.45,4.6 4.3,5 3.5,5"])


def way(family, body: int) -> list[list[tuple[float, float]]]:
    """The family's points as fractions of the box of the part they follow."""
    ys, xs = np.nonzero(g.parts(g.render(family[0]))[0][body])
    x0, y0, w, h = xs.min(), ys.min(), np.ptp(xs), np.ptp(ys)
    out = []
    for stroke in family[2]:
        pts = [tuple(float(v) for v in p.split(",")) for p in stroke.split()]
        out.append([((x * g.SIZE / 10 - x0) / w, (y * g.SIZE / 10 - y0) / h) for x, y in pts])
    return out


def build() -> dict[str, dict]:
    shapes = {}
    for family in FAMILIES:
        for text in family[1].split():
            bodies, dots = g.parts(g.render(text))
            strokes = [g.follow(bodies[0], s) for s in way(family, 0)]
            for extra in bodies[1:]:
                kind = KAF_MARK if "ك" in text else MADDA if "آ" in text else HAMZA
                strokes += [g.follow(extra, s) for s in way(kind, 0 if kind is HAMZA else 1)]
            shapes[text] = {"strokes": strokes, "dots": [[round(x, 3), round(y, 3)] for x, y in dots]}
    return shapes


def sheet(shapes: dict[str, dict], path: str) -> None:
    from PIL import Image, ImageDraw

    cols, s, zoom = 12, 300, 1.5  # the shapes keep to the middle of their square
    cut = round(g.SIZE * (1 - 1 / zoom) / 2)
    at = lambda v: ((v - 0.5) * zoom + 0.5) * s
    out = Image.new("RGB", (cols * s, -(-len(shapes) // cols) * s), "white")
    d = ImageDraw.Draw(out)
    colours = ["#1B5E20", "#1976D2", "#C2185B"]
    for n, (text, v) in enumerate(shapes.items()):
        a = np.full((g.SIZE, g.SIZE, 3), 255, np.uint8)
        a[g.render(text)] = (222, 222, 222)
        ox, oy = (cols - 1 - n % cols) * s, n // cols * s
        out.paste(Image.fromarray(a[cut:-cut, cut:-cut]).resize((s, s)), (ox, oy))
        d.rectangle((ox, oy, ox + s, oy + s), outline="#BBBBBB")
        mark = 0
        for i, line in enumerate(v["strokes"]):
            pts = [(ox + at(x), oy + at(y)) for x, y in line]
            d.line(pts, fill=colours[i], width=3)
            x, y = pts[0]
            d.ellipse((x - 7, y - 7, x + 7, y + 7), fill=colours[i])
            d.text((x - 3, y - 6), str(i + 1), fill="white")
            # Small numbers show the way along the line.
            for (x, y) in pts[1:]:
                mark += 1
                d.text((x + 3, y - 12), str(mark), fill="black")
        for x, y in v["dots"]:
            x, y = ox + at(x), oy + at(y)
            d.ellipse((x - 5, y - 5, x + 5, y + 5), outline="#C2185B", width=2)
    out.save(path)


if __name__ == "__main__":
    shapes = build()
    data = json.loads(FILE.read_text())
    data["letters"].update(shapes)
    head = json.dumps({k: v for k, v in data.items() if k != "letters"}, ensure_ascii=False, indent=1)[:-2]
    lines = ",\n".join(f"  {json.dumps(k, ensure_ascii=False)}: {json.dumps(v)}" for k, v in data["letters"].items())
    FILE.write_text(f'{head},\n "letters": {{\n{lines}\n }}\n}}\n')
    print(len(shapes), "shapes", {k: (len(v["strokes"]), len(v["dots"])) for k, v in shapes.items()})
    if len(sys.argv) > 1:
        sheet(shapes, sys.argv[1])
