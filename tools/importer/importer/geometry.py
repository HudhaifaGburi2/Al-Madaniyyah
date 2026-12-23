"""Affine transforms and rectangles, in points, y growing downwards (as in InDesign)."""
from __future__ import annotations

import statistics

from dataclasses import dataclass


@dataclass(frozen=True)
class Matrix:
    """IDML ItemTransform "a b c d tx ty": x' = a*x + c*y + tx, y' = b*x + d*y + ty."""

    a: float = 1.0
    b: float = 0.0
    c: float = 0.0
    d: float = 1.0
    tx: float = 0.0
    ty: float = 0.0

    @staticmethod
    def parse(value: str | None) -> "Matrix":
        if not value:
            return Matrix()
        nums = [float(v) for v in value.split()]
        if len(nums) != 6:
            raise ValueError(f"ItemTransform must have 6 numbers, got {value!r}")
        return Matrix(*nums)

    def apply(self, x: float, y: float) -> tuple[float, float]:
        return (self.a * x + self.c * y + self.tx, self.b * x + self.d * y + self.ty)

    def then(self, outer: "Matrix") -> "Matrix":
        """This transform followed by `outer` (child-to-group, then group-to-spread)."""
        o = outer
        return Matrix(
            a=o.a * self.a + o.c * self.b,
            b=o.b * self.a + o.d * self.b,
            c=o.a * self.c + o.c * self.d,
            d=o.b * self.c + o.d * self.d,
            tx=o.a * self.tx + o.c * self.ty + o.tx,
            ty=o.b * self.tx + o.d * self.ty + o.ty,
        )

    def inverse(self) -> "Matrix":
        det = self.a * self.d - self.b * self.c
        if abs(det) < 1e-12:
            raise ValueError("transform cannot be inverted")
        a, b, c, d = self.d / det, -self.b / det, -self.c / det, self.a / det
        return Matrix(a, b, c, d, -(a * self.tx + c * self.ty), -(b * self.tx + d * self.ty))

    @property
    def is_axis_aligned(self) -> bool:
        return abs(self.b) < 1e-9 and abs(self.c) < 1e-9


@dataclass(frozen=True)
class Rect:
    left: float
    top: float
    right: float
    bottom: float

    @property
    def width(self) -> float:
        return self.right - self.left

    @property
    def height(self) -> float:
        return self.bottom - self.top

    @property
    def center(self) -> tuple[float, float]:
        return ((self.left + self.right) / 2, (self.top + self.bottom) / 2)

    @staticmethod
    def around(points: list[tuple[float, float]]) -> "Rect":
        xs = [p[0] for p in points]
        ys = [p[1] for p in points]
        return Rect(min(xs), min(ys), max(xs), max(ys))

    def transformed(self, m: Matrix) -> "Rect":
        return Rect.around([m.apply(x, y) for x, y in
                            ((self.left, self.top), (self.right, self.top), (self.right, self.bottom), (self.left, self.bottom))])

    def union(self, other: "Rect") -> "Rect":
        return Rect(min(self.left, other.left), min(self.top, other.top), max(self.right, other.right), max(self.bottom, other.bottom))

    def contains(self, x: float, y: float) -> bool:
        return self.left <= x <= self.right and self.top <= y <= self.bottom

    def expanded(self, by: float) -> "Rect":
        return Rect(self.left - by, self.top - by, self.right + by, self.bottom + by)

    def intersection(self, other: "Rect") -> "Rect | None":
        r = Rect(max(self.left, other.left), max(self.top, other.top), min(self.right, other.right), min(self.bottom, other.bottom))
        return r if r.width > 0 and r.height > 0 else None

    def as_list(self, digits: int = 2) -> list[float]:
        return [round(self.left, digits), round(self.top, digits), round(self.width, digits), round(self.height, digits)]


def union_all(rects: list[Rect]) -> Rect:
    out = rects[0]
    for r in rects[1:]:
        out = out.union(r)
    return out


def reading_order(rects: list[Rect], overlap: float = 0.5, tall: float = 1.5) -> list[int]:
    """Indices of `rects` in Arabic reading order: rows top to bottom, each row right to left.

    Two boxes share a row when they overlap vertically by at least `overlap` of the
    shorter one's height, so a frame nudged a point up or down stays in its row.
    A box more than `tall` times the median height (a side frame, a heading cell
    spanning two rows) joins the row it starts in but does not widen it, so the
    rows beside it are still read one at a time.
    """
    median = statistics.median(r.height for r in rects) if rects else 0.0

    def over_tall(r: Rect) -> bool:
        return median > 0 and r.height > tall * median

    order = sorted(range(len(rects)), key=lambda i: (rects[i].top, -rects[i].right))
    rows: list[list[int]] = []
    row_top = row_bottom = 0.0
    band_from_tall = False
    for i in order:
        r = rects[i]
        if rows:
            shared = min(row_bottom, r.bottom) - max(row_top, r.top)
            shorter = max(min(row_bottom - row_top, r.height), 1e-6)
            if shared >= overlap * shorter:
                rows[-1].append(i)
                if not over_tall(r):
                    if band_from_tall:  # the row began with a tall box: its band is this box's
                        row_top, row_bottom, band_from_tall = r.top, r.bottom, False
                    else:
                        row_top, row_bottom = min(row_top, r.top), max(row_bottom, r.bottom)
                continue
        rows.append([i])
        row_top, row_bottom = r.top, r.bottom
        band_from_tall = over_tall(r)
    result: list[int] = []
    for row in rows:
        result.extend(sorted(row, key=lambda i: (-rects[i].right, rects[i].top)))
    return result
