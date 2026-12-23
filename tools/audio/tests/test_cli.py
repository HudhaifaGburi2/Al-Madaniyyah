"""The whole tool, run through its command line on SYNTHETIC audio (see synth.py)."""

from __future__ import annotations

import csv
import json
import subprocess
import wave
from pathlib import Path

import numpy as np
import pytest

from audiomatch import media
from audiomatch.cli import main
from conftest import needs_ffmpeg, probe
from synth import concat, run_of_sounds, silence, tone, write_wav

pytestmark = needs_ffmpeg


def run_cli(*args: str | Path) -> int:
    return main([str(a) for a in args])


def read_rows(path: Path) -> list[dict[str, str]]:
    with path.open(newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def loudness_of(path: Path) -> float:
    return media.measure(media.decode(path)).integrated_lufs


# -- one file per item --------------------------------------------------------

def test_per_item_files_become_trimmed_normalised_mono_aac_clips(small_section, app_dir, tmp_path):
    r1 = tmp_path / "rec" / "reciter-1"
    write_wav(r1 / "alif.wav", concat(silence(0.8), tone(300, 0.6, amp=0.05), silence(1.2)))
    write_wav(r1 / "ba.wav", concat(silence(0.3), tone(300, 0.6, amp=0.6), silence(0.3)))
    write_wav(r1 / "ta.wav", concat(silence(0.5), tone(300, 0.35, amp=0.3), silence(0.5)))
    code = run_cli(small_section, "--reciter", f"reciter-1={r1}", "--app-dir", app_dir,
                   "--review-dir", tmp_path / "review")
    assert code == 1  # page 2 has no clips yet

    clips = {i: app_dir / "assets/audio/mini" / f"{i}-reciter-1.m4a" for i in ("alif", "ba", "ta")}
    for path in clips.values():
        info = probe(path)
        assert (info["codec"], info["profile"], info["channels"], info["rate"]) == ("aac", "LC", 1, 44100)
        assert "mp4" in info["format"]
    # Trimmed: a 0.6 s tone in a 2.6 s file becomes about 0.6 s plus two 0.08 s pads.
    assert probe(clips["alif"])["duration"] == pytest.approx(0.76, abs=0.08)
    # Same loudness whatever the input level (0.05 vs 0.6 amplitude is 21.6 dB apart).
    levels = [loudness_of(clips[i]) for i in ("alif", "ba")]
    assert abs(levels[0] - levels[1]) < 0.7
    for lv in levels:
        assert lv == pytest.approx(-16.0, abs=1.5)
    # A short clip is measured too (padding for the 400 ms blocks), within the tolerance.
    assert loudness_of(clips["ta"]) == pytest.approx(-16.0, abs=2.5)


def test_true_peak_ceiling_wins_over_loudness(small_section, app_dir, tmp_path):
    # A spiky signal: reaching -16 LUFS would push its peak past -1.5 dBTP.
    rng = np.random.default_rng(1)
    spikes = np.zeros(int(0.6 * 48000), dtype=np.float32)
    spikes[rng.integers(0, spikes.size, 40)] = 0.9
    r1 = tmp_path / "rec" / "r"
    write_wav(r1 / "ba.wav", concat(silence(0.3), tone(300, 0.6, amp=0.02) + spikes, silence(0.3)))
    run_cli(small_section, "--reciter", f"r={r1}", "--app-dir", app_dir, "--review-dir", tmp_path / "rv")
    clip = media.decode(app_dir / "assets/audio/mini/ba-r.m4a")
    assert 20 * np.log10(np.max(np.abs(clip))) < -0.5
    note = next(r for r in read_rows(tmp_path / "rv" / "review.csv") if r["item"] == "ba")["note"]
    assert "peak-limited" in note


# -- long files ---------------------------------------------------------------

def test_long_page_file_is_cut_in_order_and_every_cut_is_listed(sample_section, app_dir, tmp_path):
    samples, truth = run_of_sounds(7)
    r1 = tmp_path / "rec" / "reciter-1"
    write_wav(r1 / "sample-p1.wav", samples)
    review = tmp_path / "review"
    run_cli(sample_section, "--reciter", f"reciter-1={r1}", "--app-dir", app_dir, "--review-dir", review)

    rows = [r for r in read_rows(review / "review.csv") if r["status"] == "clip"]
    items = ["alif", "ba", "ta", "tha", "jim", "hha", "kha"]
    assert [r["item"] for r in rows] == items
    for r, (start, end) in zip(rows, truth):
        # The clip starts a pad (0.08 s) before the sound and ends a pad after it.
        assert float(r["start"]) == pytest.approx(start - 0.08, abs=0.03)
        assert float(r["end"]) == pytest.approx(end + 0.08, abs=0.03)
        assert r["teacher_ok"] == ""
        assert (app_dir / r["clip"]).is_file()
    html = (review / "review.html").read_text(encoding="utf-8")
    assert "sample-p1.wav" in html and "<audio controls" in html and "ب" in html


def test_count_mismatch_is_refused_with_hints_and_nothing_is_written(sample_section, app_dir, tmp_path, capsys):
    before = sample_section.read_text(encoding="utf-8")
    samples, _ = run_of_sounds(6)  # page 1 has 7 items
    r1 = tmp_path / "rec" / "reciter-1"
    write_wav(r1 / "sample-p1.wav", samples)
    review = tmp_path / "review"
    code = run_cli(sample_section, "--reciter", f"reciter-1={r1}", "--app-dir", app_dir, "--review-dir", review)
    out = capsys.readouterr().out

    assert code == 1
    assert "reciter-1/sample-p1.wav: found 6 sound(s) for 7 item(s)" in out
    assert "--silence-db" in out and "Fewer sounds (6) than items (7)" in out
    assert not (app_dir / "assets").exists()  # no clip from the refused file
    data = json.loads(sample_section.read_text(encoding="utf-8"))
    assert all("audio" not in it for p in data["pages"] for it in p["items"])
    assert sample_section.read_text(encoding="utf-8") == before
    refused = [r for r in read_rows(review / "review.csv") if r["status"] == "refused"]
    assert len(refused) == 6 and all(r["start"] and r["end"] and not r["item"] for r in refused)


def test_more_sounds_than_items_is_refused_too(small_section, app_dir, tmp_path, capsys):
    samples, _ = run_of_sounds(4)
    r1 = tmp_path / "rec" / "r"
    write_wav(r1 / "m1.wav", samples)
    assert run_cli(small_section, "--reciter", f"r={r1}", "--app-dir", app_dir, "--review-dir", tmp_path / "rv") == 1
    out = capsys.readouterr().out
    assert "found 4 sound(s) for 3 item(s)" in out and "skip_start" in out
    assert not (app_dir / "assets").exists()


def test_skip_start_in_the_mapping_drops_an_announcement_and_lists_it(small_section, app_dir, tmp_path):
    samples, _ = run_of_sounds(4)  # an "announcement" and then the 3 items
    r1 = tmp_path / "rec" / "r"
    write_wav(r1 / "Track 1.wav", samples)
    mapping = tmp_path / "map.csv"
    mapping.write_text("reciter,file,page,skip_start\nr,Track 1.wav,1,1\n", encoding="utf-8")
    run_cli(small_section, "--reciter", f"r={r1}", "--app-dir", app_dir, "--mapping", mapping,
            "--review-dir", tmp_path / "rv")
    rows = read_rows(tmp_path / "rv" / "review.csv")
    assert [r["status"] for r in rows if r["number"] == "1"] == ["skipped"]
    assert [r["item"] for r in rows if r["status"] == "clip"] == ["alif", "ba", "ta"]


# -- the section file ---------------------------------------------------------

def test_audio_maps_are_written_default_voice_first_and_the_rest_kept(sample_section, app_dir, tmp_path):
    data = json.loads(sample_section.read_text(encoding="utf-8"))
    data["pages"][0]["items"][1]["audio"] = {"reciter-3": "assets/audio/old/ba-3.m4a"}
    sample_section.write_text(json.dumps(data, ensure_ascii=False, indent=1), encoding="utf-8")

    r1, r2 = tmp_path / "rec" / "r1", tmp_path / "rec" / "r2"
    write_wav(r1 / "ba.wav", concat(silence(0.3), tone(300, 0.5), silence(0.3)))
    write_wav(r2 / "ba.wav", concat(silence(0.3), tone(330, 0.5), silence(0.3)))
    run_cli(sample_section, "--reciter", f"reciter-2={r2}", "--reciter", f"reciter-1={r1}",
            "--voices", "reciter-1,reciter-2,reciter-3", "--app-dir", app_dir, "--review-dir", tmp_path / "rv")

    text = sample_section.read_text(encoding="utf-8")
    new = json.loads(text)
    ba = new["pages"][0]["items"][1]
    assert list(ba["audio"]) == ["reciter-1", "reciter-2", "reciter-3"]
    assert ba["audio"]["reciter-1"] == "assets/audio/sample-letters/ba-reciter-1.m4a"
    assert ba["audio"]["reciter-3"] == "assets/audio/old/ba-3.m4a"
    # Everything else is untouched, and the file keeps its look: Arabic as is, indent 1.
    for page_old, page_new in zip(data["pages"], new["pages"]):
        for a, b in zip(page_old["items"], page_new["items"]):
            assert {k: v for k, v in a.items() if k != "audio"} == {k: v for k, v in b.items() if k != "audio"}
    assert list(new) == list(data)
    assert '"ar": "باء"' in text and '\n "format": 1' in text
    assert "audio" not in new["pages"][0]["items"][0]  # alif got nothing and had nothing


def test_missing_list_names_every_item_and_voice_without_a_clip(small_section, app_dir, tmp_path, capsys):
    r1 = tmp_path / "rec" / "r1"
    write_wav(r1 / "alif.wav", concat(silence(0.3), tone(300, 0.5), silence(0.3)))
    code = run_cli(small_section, "--reciter", f"r1={r1}", "--voices", "r1,r2", "--app-dir", app_dir,
                   "--review-dir", tmp_path / "rv")
    assert code == 1
    rows = read_rows(tmp_path / "rv" / "missing.csv")
    assert len(rows) == 6 * 2 - 1
    assert {"page": "m1", "item": "alif", "text": "ا", "reciter": "r2", "reason": "no clip"} in rows
    assert not any(r["item"] == "alif" and r["reciter"] == "r1" for r in rows)
    out = capsys.readouterr().out
    assert "Items still without a clip (11):" in out and "m2  hha  ح  r1: no clip" in out


def test_a_listed_clip_whose_file_is_gone_counts_as_missing(small_section, app_dir, tmp_path):
    data = json.loads(small_section.read_text(encoding="utf-8"))
    data["pages"][0]["items"][0]["audio"] = {"r1": "assets/audio/mini/gone.m4a"}
    small_section.write_text(json.dumps(data, ensure_ascii=False, indent=1), encoding="utf-8")
    r1 = tmp_path / "rec" / "r1"
    r1.mkdir(parents=True)
    run_cli(small_section, "--reciter", f"r1={r1}", "--app-dir", app_dir, "--review-dir", tmp_path / "rv")
    rows = read_rows(tmp_path / "rv" / "missing.csv")
    assert {"page": "m1", "item": "alif", "text": "ا", "reciter": "r1",
            "reason": "file not found: assets/audio/mini/gone.m4a"} in rows


def test_everything_matched_exits_zero(small_section, app_dir, tmp_path, capsys):
    r1 = tmp_path / "rec" / "r1"
    for page in ("m1", "m2"):
        write_wav(r1 / f"{page}.wav", run_of_sounds(3)[0])
    (app_dir / "pubspec.yaml").write_text("flutter:\n  assets:\n    - assets/audio/mini/\n", encoding="utf-8")
    assert run_cli(small_section, "--reciter", f"r1={r1}", "--app-dir", app_dir, "--review-dir", tmp_path / "rv") == 0
    out = capsys.readouterr().out
    assert "Every item has a clip from every voice." in out and "not listed" not in out


def test_pubspec_without_the_folder_is_pointed_out(small_section, app_dir, tmp_path, capsys):
    (app_dir / "pubspec.yaml").write_text("flutter:\n  assets:\n    - assets/content/\n", encoding="utf-8")
    r1 = tmp_path / "rec" / "r1"
    write_wav(r1 / "ba.wav", concat(silence(0.3), tone(300, 0.5), silence(0.3)))
    run_cli(small_section, "--reciter", f"r1={r1}", "--app-dir", app_dir, "--review-dir", tmp_path / "rv")
    assert "assets/audio/mini/ is not listed under flutter: assets:" in capsys.readouterr().out


# -- other outputs ------------------------------------------------------------

def test_dry_run_writes_only_the_review(small_section, app_dir, tmp_path):
    before = small_section.read_bytes()
    r1 = tmp_path / "rec" / "r1"
    write_wav(r1 / "m1.wav", run_of_sounds(3)[0])
    run_cli(small_section, "--reciter", f"r1={r1}", "--app-dir", app_dir, "--dry-run", "--review-dir", tmp_path / "rv")
    assert small_section.read_bytes() == before
    assert not (app_dir / "assets").exists()
    assert len([r for r in read_rows(tmp_path / "rv" / "review.csv") if r["status"] == "clip"]) == 3


def test_a_one_item_file_that_may_hold_a_repeat_needs_a_look(small_section, app_dir, tmp_path, capsys):
    r1 = tmp_path / "rec" / "reciter-1"
    for item in ("alif", "ba", "ta", "ha", "hha", "tta"):
        write_wav(r1 / f"{item}.wav", concat(silence(0.3), tone(300, 0.5), silence(0.3)))
    args = [small_section, "--reciter", f"reciter-1={r1}", "--app-dir", app_dir, "--dry-run"]
    assert run_cli(*args, "--review-dir", tmp_path / "rv1") == 0  # every item, one sound each: nothing to look at
    write_wav(r1 / "ba.wav", concat(silence(0.3), tone(300, 0.5), silence(0.6), tone(300, 0.5), silence(0.3)))
    capsys.readouterr()
    assert run_cli(*args, "--review-dir", tmp_path / "rv2") == 1  # exit 0 promises nothing needs a look
    out = capsys.readouterr().out
    assert "listen for a repeat" in out and "ba" in out


def test_ear_reference_copies_are_16k_mono_pcm_wav(small_section, app_dir, tmp_path):
    r1 = tmp_path / "rec" / "reciter-1"
    write_wav(r1 / "ba.wav", concat(silence(0.3), tone(300, 0.5), silence(0.3)))
    refs = tmp_path / "refs"
    run_cli(small_section, "--reciter", f"reciter-1={r1}", "--app-dir", app_dir, "--ear-refs", refs,
            "--review-dir", tmp_path / "rv")
    with wave.open(str(refs / "mini" / "ba" / "reciter-1.wav")) as w:
        assert (w.getframerate(), w.getnchannels(), w.getsampwidth()) == (16000, 1, 2)
        assert w.getnframes() / 16000 == pytest.approx(0.66, abs=0.08)
    # The item's text goes beside its clips, so the ear knows two items with the same
    # text are the same sound (services/ear/ear/refs.py).
    assert (refs / "mini" / "ba" / "text.txt").read_text(encoding="utf-8") == "ب"


def test_unmatched_files_get_a_mapping_template_and_compressed_inputs_decode(small_section, app_dir, tmp_path):
    r1 = tmp_path / "rec" / "r1"
    src = write_wav(tmp_path / "tmp.wav", concat(silence(0.3), tone(300, 0.5), silence(0.3)))
    r1.mkdir(parents=True)
    subprocess.run(["ffmpeg", "-v", "error", "-i", str(src), "-c:a", "aac", str(r1 / "ba.m4a")], check=True)
    subprocess.run(["ffmpeg", "-v", "error", "-i", str(src), str(r1 / "Track <7>.mp3")], check=True)
    run_cli(small_section, "--reciter", f"r1={r1}", "--app-dir", app_dir, "--review-dir", tmp_path / "rv")
    assert (app_dir / "assets/audio/mini/ba-r1.m4a").is_file()
    rows = read_rows(tmp_path / "rv" / "unmatched.csv")
    assert rows == [{"reciter": "r1", "file": "Track <7>.mp3", "item": "", "page": "", "items": "",
                     "skip_start": "", "skip_end": "", "silence_db": "", "min_gap": "", "min_sound": ""}]
    html = (tmp_path / "rv" / "review.html").read_text(encoding="utf-8")
    assert "Track &lt;7&gt;.mp3" in html and "Track <7>" not in html


def test_bad_input_exits_two(small_section, app_dir, tmp_path, capsys):
    assert run_cli(small_section, "--reciter", "r1=/no/such/folder", "--app-dir", app_dir) == 2
    assert run_cli(small_section, "--reciter", "bad id=" + str(tmp_path), "--app-dir", app_dir) == 2
    r1 = tmp_path / "r1"
    r1.mkdir()
    assert run_cli(small_section, "--reciter", f"r1={r1}", "--voices", "r2", "--app-dir", app_dir) == 2
    broken = tmp_path / "broken.json"
    broken.write_text("{", encoding="utf-8")
    assert run_cli(broken, "--reciter", f"r1={r1}", "--app-dir", app_dir) == 2
