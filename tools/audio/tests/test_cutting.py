"""Cutting at silences, on SYNTHETIC tones and noise (see synth.py)."""

from __future__ import annotations

import numpy as np
import pytest

from audiomatch import cutting
from audiomatch.cutting import CutSettings
from synth import RATE, concat, noise, run_of_sounds, silence, tone

TOL = 0.03  # seconds: one 20 ms frame plus rounding


def test_finds_each_sound_at_its_true_time():
    samples, truth = run_of_sounds(7)
    a = cutting.analyse(samples, RATE, CutSettings())
    assert len(a.sounds) == 7
    for snd, (start, end) in zip(a.sounds, truth):
        assert snd.start == pytest.approx(start, abs=TOL)
        assert snd.end == pytest.approx(end, abs=TOL)
    assert a.ignored == []


def test_threshold_is_relative_to_the_loudest_moment_so_quiet_files_still_cut():
    samples, truth = run_of_sounds(5, amp=0.01)  # about -40 dBFS
    a = cutting.analyse(samples, RATE, CutSettings())
    assert len(a.sounds) == 5


def test_short_click_is_ignored_and_listed_not_hidden():
    click = noise(0.03, amp=0.5, seed=9)
    samples = concat(silence(0.4), tone(300, 0.5), silence(0.6), click, silence(0.6), tone(400, 0.5), silence(0.4))
    a = cutting.analyse(samples, RATE, CutSettings())
    assert len(a.sounds) == 2
    assert len(a.ignored) == 1
    assert a.ignored[0].start == pytest.approx(1.5, abs=TOL)


def test_pause_shorter_than_min_gap_stays_inside_one_sound():
    samples = concat(silence(0.4), tone(300, 0.3), silence(0.15), tone(300, 0.3), silence(0.4))
    a = cutting.analyse(samples, RATE, CutSettings(min_gap=0.35))
    assert len(a.sounds) == 1
    assert a.merged_gaps and a.merged_gaps[0] == pytest.approx(0.15, abs=TOL)
    b = cutting.analyse(samples, RATE, CutSettings(min_gap=0.1))
    assert len(b.sounds) == 2


def test_silent_file_has_no_sounds():
    a = cutting.analyse(silence(2.0), RATE, CutSettings())
    assert a.sounds == []


def test_clip_bounds_pad_but_never_cross_the_middle_of_a_gap():
    samples, truth = run_of_sounds(3, gap=0.4)
    s = CutSettings(pad=0.5, min_gap=0.3)
    a = cutting.analyse(samples, RATE, s)
    start, end = cutting.clip_bounds(a.sounds, 1, s, a.duration)
    assert start == pytest.approx((a.sounds[0].end + a.sounds[1].start) / 2)
    assert end == pytest.approx((a.sounds[1].end + a.sounds[2].start) / 2)
    first_start, _ = cutting.clip_bounds(a.sounds, 0, s, a.duration)
    assert first_start == pytest.approx(max(0.0, a.sounds[0].start - 0.5))


def test_whole_bounds_trim_leading_and_trailing_silence_and_edge_clicks():
    click = noise(0.02, amp=0.6, seed=3)
    samples = concat(click, silence(1.0), tone(300, 0.5), silence(1.5))
    s = CutSettings(pad=0.08)
    a = cutting.analyse(samples, RATE, s)
    start, end = cutting.whole_bounds(a, s)
    assert start == pytest.approx(1.02 - 0.08, abs=TOL)
    assert end == pytest.approx(1.52 + 0.08, abs=TOL)


def test_extract_fades_both_ends_and_removes_dc():
    x = np.full(RATE, 0.5, dtype=np.float32) + tone(300, 1.0)
    clip = cutting.extract(x, RATE, 0.1, 0.9)
    assert abs(float(clip.mean())) < 0.01
    assert abs(clip[0]) < 1e-3 and abs(clip[-1]) < 1e-3


def test_hints_for_too_few_sounds_name_the_gap_to_try():
    samples = concat(silence(0.4), tone(300, 0.4), silence(0.25), tone(350, 0.4), silence(0.6), tone(400, 0.4), silence(0.4))
    s = CutSettings(min_gap=0.35)
    a = cutting.analyse(samples, RATE, s)
    assert len(a.sounds) == 2
    hints = " ".join(cutting.mismatch_hints(a, 3, s))
    assert "Fewer sounds (2) than items (3)" in hints
    assert "--min-gap 0.2" in hints  # the merged pause was 0.25 s
    assert "--silence-db" in hints


def test_hints_for_too_many_sounds_point_at_the_short_one():
    samples = concat(silence(0.4), tone(300, 0.5), silence(0.6), noise(0.15, seed=2), silence(0.6), tone(400, 0.5), silence(0.4))
    s = CutSettings()
    a = cutting.analyse(samples, RATE, s)
    assert len(a.sounds) == 3
    hints = " ".join(cutting.mismatch_hints(a, 2, s))
    assert "More sounds (3) than items (2)" in hints
    assert "Sound 2 at 1.4" in hints and "much shorter than the others" in hints
    assert "--min-sound 0.1" in hints
    assert "skip_start" in hints


def test_no_hint_that_would_also_remove_real_items_when_sounds_are_alike():
    samples, _ = run_of_sounds(4)
    a = cutting.analyse(samples, RATE, CutSettings())
    hints = " ".join(cutting.mismatch_hints(a, 3, CutSettings()))
    assert "--min-sound" not in hints and "--min-gap" not in hints
    assert "alike in length and spacing" in hints


def test_hint_for_one_item_split_by_a_short_pause():
    samples = concat(silence(0.4), tone(300, 0.5), silence(0.8), tone(320, 0.25), silence(0.4), tone(320, 0.25),
                     silence(0.8), tone(400, 0.5), silence(0.4))
    a = cutting.analyse(samples, RATE, CutSettings())
    assert len(a.sounds) == 4
    hints = " ".join(cutting.mismatch_hints(a, 3, CutSettings()))
    assert "The pause after sound 2 (0.3" in hints and "--min-gap 0.40" in hints


def test_hint_for_items_run_together_points_at_the_long_sound():
    samples = concat(silence(0.4), tone(300, 0.5), silence(0.8), tone(320, 1.1), silence(0.8), tone(400, 0.5), silence(0.4))
    a = cutting.analyse(samples, RATE, CutSettings())
    hints = " ".join(cutting.mismatch_hints(a, 4, CutSettings()))
    assert "Sound 2 at 1.69-2.81s is much longer" in hints


def test_frame_levels_stay_light_on_a_long_file():
    x = np.zeros(RATE * 600, dtype=np.float32)  # ten minutes
    levels = cutting.frame_levels(x, RATE)
    assert levels.size == pytest.approx(60000, abs=5)
