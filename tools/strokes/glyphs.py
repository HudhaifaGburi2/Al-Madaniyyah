"""Draws an Arabic shape with the lesson font and finds its middle line and dots."""
from pathlib import Path

import freetype
import numpy as np
import uharfbuzz as hb
from scipy import ndimage
from skimage.graph import route_through_array
from skimage.measure import approximate_polygon
from skimage.morphology import skeletonize

FONT = Path(__file__).parents[2] / "app/assets/fonts/AmiriQuran-Regular.ttf"
SIZE = 400  # pixels for the unit square used in strokes.json


def render(text: str) -> np.ndarray:
    """The shape as a SIZE x SIZE picture, centred, at one scale for every shape."""
    blob = hb.Blob.from_file_path(str(FONT))
    font = hb.Font(hb.Face(blob))
    buf = hb.Buffer()
    buf.add_str(text)
    buf.guess_segment_properties()
    hb.shape(font, buf)
    face = freetype.Face(str(FONT))
    ppem = 200
    face.set_pixel_sizes(0, ppem)
    k = ppem / face.units_per_EM
    big = np.zeros((SIZE * 3, SIZE * 3), bool)
    x, base = SIZE, SIZE * 1.5
    for info, pos in zip(buf.glyph_infos, buf.glyph_positions):
        face.load_glyph(info.codepoint, freetype.FT_LOAD_RENDER | freetype.FT_LOAD_NO_HINTING)
        g = face.glyph
        b = g.bitmap
        if b.width:
            a = np.array(b.buffer, np.uint8).reshape(b.rows, b.pitch)[:, : b.width] > 100
            left = int(x + pos.x_offset * k + g.bitmap_left)
            top = int(base - pos.y_offset * k - g.bitmap_top)
            big[top : top + b.rows, left : left + b.width] |= a
        x += pos.x_advance * k
    ys, xs = np.nonzero(big)
    cy, cx = (ys.min() + ys.max()) // 2, (xs.min() + xs.max()) // 2
    h = SIZE // 2
    return big[cy - h : cy + h, cx - h : cx + h]


def parts(img: np.ndarray):
    """(bodies, dots): each body as its own picture, largest first; dots as centres, right to left."""
    lab, n = ndimage.label(img, np.ones((3, 3)))
    bodies, dots = [], []
    for i in range(1, n + 1):
        m = lab == i
        ys, xs = np.nonzero(m)
        w, h, area = np.ptp(xs) + 1, np.ptp(ys) + 1, m.sum()
        # A dot is a small full lozenge; a hamza, madda or the mark in kaf is not full.
        if h < 32 and 32 < w < 60:  # two dots that touch
            for half in (xs >= xs.mean(), xs < xs.mean()):
                dots.append((xs[half].mean() / SIZE, ys[half].mean() / SIZE))
        elif max(w, h) < 40 and area > 0.42 * w * h:
            dots.append((xs.mean() / SIZE, ys.mean() / SIZE))
        else:
            bodies.append(m)
    bodies.sort(key=lambda m: -m.sum())
    dots.sort(key=lambda d: -d[0])
    if len(dots) == 3:  # the pair first, then the one above it
        top = min(dots, key=lambda d: d[1])
        dots.sort(key=lambda d: d == top)
    return bodies, dots


def middle_line(m: np.ndarray) -> np.ndarray:
    return skeletonize(m)


def follow(m: np.ndarray, way: list[tuple[float, float]]) -> list[tuple[float, float]]:
    """The line through [way] (fractions of the body's own box) that keeps to its middle."""
    skel = middle_line(m)
    ys, xs = np.nonzero(m)
    x0, y0, w, h = xs.min(), ys.min(), np.ptp(xs), np.ptp(ys)
    sy, sx = np.nonzero(skel)
    points = []
    for fx, fy in way:
        i = np.argmin((sx - (x0 + fx * w)) ** 2 + (sy - (y0 + fy * h)) ** 2)
        points.append((int(sy[i]), int(sx[i])))
    cost = np.where(skel, 1.0, np.where(m, 6.0, 60.0))
    line = [points[0]]
    for a, b in zip(points, points[1:]):
        if a != b:
            line += route_through_array(cost, a, b, fully_connected=True, geometric=True)[0][1:]
    thin = approximate_polygon(np.array(line, float), 2.0)
    return [(round(x / SIZE, 3), round(y / SIZE, 3)) for y, x in thin]
