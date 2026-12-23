"""Reading order when one box is two rows tall (a side frame, a heading cell with RowSpan 2)."""
from __future__ import annotations

from conftest import HERE  # noqa: F401  (puts the importer on the path)

from importer.geometry import Rect, reading_order


def _order(named: dict[str, Rect]) -> list[str]:
    names = list(named)
    return [names[i] for i in reading_order(list(named.values()))]


def test_a_tall_frame_on_the_right_does_not_pull_the_next_row_into_its_own():
    boxes = {"tall": Rect(500, 0, 580, 100)}
    for r, top in enumerate((0, 50)):
        for c, left in enumerate((340, 180, 20)):
            boxes[f"r{r}c{c}"] = Rect(left, top, left + 80, top + 40)
    assert _order(boxes) == ["tall", "r0c0", "r0c1", "r0c2", "r1c0", "r1c1", "r1c2"]


def test_a_tall_frame_on_the_left_ends_the_first_row():
    boxes = {"tall": Rect(20, 0, 100, 100)}
    for r, top in enumerate((0, 50)):
        for c, left in enumerate((460, 300, 140)):
            boxes[f"r{r}c{c}"] = Rect(left, top, left + 80, top + 40)
    assert _order(boxes) == ["r0c0", "r0c1", "r0c2", "tall", "r1c0", "r1c1", "r1c2"]


def test_a_heading_cell_two_rows_tall_in_a_right_to_left_table():
    boxes = {"h": Rect(400, 0, 580, 80),
             "c1r0": Rect(220, 0, 380, 40), "c2r0": Rect(40, 0, 200, 40),
             "c1r1": Rect(220, 40, 380, 80), "c2r1": Rect(40, 40, 200, 80)}
    assert _order(boxes) == ["h", "c1r0", "c2r0", "c1r1", "c2r1"]


def test_frames_nudged_up_or_down_stay_in_their_row():
    boxes = {"a": Rect(400, 0, 480, 40), "b": Rect(300, 3, 380, 43), "c": Rect(200, -2, 280, 38),
             "d": Rect(400, 60, 480, 100), "e": Rect(300, 58, 380, 98)}
    assert _order(boxes) == ["a", "b", "c", "d", "e"]
