# tools/audio: match the reciters' recordings to the items (P0-13)

Takes a section file (`docs/content-format.md`) and a folder of recordings per
reciter. Writes one clip per item and reciter into the app, fills in each item's
`audio` map, and writes a review sheet so the teacher can check every cut (R-07).
It accepts both shapes of delivery from Q-02: one file per item, or long files (one
per page or per section) that it cuts at the reciter's pauses.

Nothing here has run on a real recitation yet: the recordings (IN-02) have not
arrived. The tests use generated tones and noise only.

## Setup

Python 3.11 and ffmpeg (`apt install ffmpeg`). From this folder:

```sh
uv venv --python 3.11 .venv
uv pip install --python .venv/bin/python --require-hashes -r requirements.txt -r requirements-dev.txt
# or: python3.11 -m venv .venv && .venv/bin/pip install --require-hashes -r requirements.txt -r requirements-dev.txt
.venv/bin/python -m pytest
```

The only runtime dependency is numpy (BSD-3-Clause). ffmpeg is called as a separate
program, so no codec library is linked in. Pins are in `requirements*.txt` (with
hashes), generated from `requirements*.in` by `uv pip compile --generate-hashes`.

## Run

```sh
cd tools/audio
.venv/bin/python -m audiomatch ../../app/assets/content/letters.json \
  --reciter reciter-1=/path/to/recordings/reciter-1 \
  --reciter reciter-2=/path/to/recordings/reciter-2 \
  --reciter reciter-3=/path/to/recordings/reciter-3 \
  --app-dir ../../app \
  --ear-refs ../../services/ear/refs
```

- `--voices reciter-2,reciter-1,reciter-3` sets the order of every `audio` map, default
  voice first (D-10). Without it, the `--reciter` order is used. Reciters named in
  `--voices` with no folder yet are still checked, so their clips show as missing.
- Clips go to `<app-dir>/<asset-dir>/<item>-<reciter>.m4a`; `--asset-dir` defaults to
  `assets/audio/<section id>` and is what the JSON records. That folder must be listed
  under `flutter: assets:` in `app/pubspec.yaml`. The tool reads the pubspec and says
  so when the folder is missing, but never edits it.
- `--ear-refs DIR` also writes a 16 kHz mono PCM WAV of every clip to
  `DIR/<section>/<item>/<reciter>.wav`, with the item's text in `text.txt` beside it,
  the reference set the ear service loads at start-up (see `services/ear`). The text
  lets the ear treat the same letter on two pages as one sound, not as rivals.
- `--dry-run` finds and matches the cuts and writes only the review sheet: use it to
  tune the cutting settings before writing anything.
- `--out-json` writes the updated section elsewhere; by default it is updated in place.
- The review sheet goes to `audio-review/<section id>/` (or `--review-dir`).

Exit status: `0` when every item has a clip from every voice and nothing needs a look;
`1` when the run finished but something is listed (refused, unmatched, conflicting,
missing, or a one-item file with more than one sound, which may hold a repeat); `2` when the input could not be used.

## Which file is which item

Matching is exact, never fuzzy. The sample alone has `ha`/`hha`, `ta`/`tta` and
`dal`/`dhal`, so a near-name guess would put the wrong sound under a letter. A file is
matched by, in order:

1. a row of the mapping CSV (`--mapping`);
2. its name without extension equal to an item id: `ba.wav` is item `ba`;
3. its name equal to an item's Arabic text or Arabic name, if only one item has it:
   `ب.mp3` or `باء.mp3`;
4. its name equal to a page id: a long file for that page, cut at silences;
5. its name equal to the section id: a long file for the whole section.

Anything else is listed as unmatched, and `unmatched.csv` holds a mapping row for
each, ready to fill in. Two files for one item and reciter are a conflict: neither is
used, both are listed. Sub-folders are searched; their paths are the `file` column.

### Mapping CSV

```csv
reciter,file,item,page,items,skip_start,skip_end,silence_db,min_gap,min_sound
reciter-1,Track 01.mp3,ba,,,,,,,
,Track 02.mp3,,2,,1,,,,
reciter-3,side-b/07.wav,,,alif ba ta,,,-30,0.5,
```

- `reciter` empty means the row applies to every reciter's folder.
- Exactly one of `item` (a one-item file), `page` (page id, or printed page number) or
  `items` (item ids in spoken order, separated by spaces) per row.
- `skip_start` / `skip_end`: sounds to leave out at the start or end of a long file, for
  example a spoken page announcement. Skipped sounds still appear in the review sheet.
- `silence_db`, `min_gap`, `min_sound`: cutting settings for this file only.

## Cutting long files

The file is decoded to mono, split into 20 ms frames, and a frame is silence when it is
`--silence-db` (default -35) dB below the loudest frame of the file, or below -60 dBFS.
Pauses shorter than `--min-gap` (0.35 s) stay inside a sound; sounds shorter than
`--min-sound` (0.12 s) are treated as clicks or breaths and listed as `ignored`. Each
clip keeps `--pad` (0.08 s) before and after its sound, never past the middle of the
pause to its neighbour, with a 5 ms fade at each end.

**The count must match.** If a file has more or fewer sounds than its items, nothing
is written from it, the section file is not changed for those items, and the run lists
the file with every sound it found and advice: the pauses that were too short, the
sound that is much longer or shorter than the others, and the setting to try. Advice
that would also remove real items (when all sounds look alike) is not given; the file
then needs a listen.

One-item files are trimmed the same way, from the first sound to the last, so a
recording with a repeat in it is kept whole and flagged in the review sheet.

## The clips

AAC-LC in an MPEG-4 audio file (`.m4a`), mono, 44.1 kHz, 64 kbit/s, metadata removed,
index at the front (`+faststart`). About 8 KB per second of speech.

Why AAC in m4a and not Ogg/Opus: just_audio plays files with ExoPlayer on Android and
AVFoundation on iOS, so the format must suit both platforms' own decoders.

- Android lists AAC LC in MPEG-4 (.m4a) as supported on every version; Opus needs
  Android 5.0+ ([Android supported media formats](https://developer.android.com/media/platform/supported-formats)).
- iOS: an Apple media engineer writes that "Opus audio is only supported beginning in
  iOS 17, and only in MP4 files", and that AAC should be supplied for older versions
  ([Apple Developer Forums](https://developer.apple.com/forums/thread/759210)). Ogg
  files do not play in AVPlayer.
- just_audio's own page recommends M4A "because this is capable of embedding an
  accurate seek table" ([pub.dev/packages/just_audio](https://pub.dev/packages/just_audio)).
- `docs/content-format.md` already shows `.m4a` paths.

Playback on real phones has not been tried: the app has no audio package yet.

Loudness: each clip gets one linear gain to reach -16 LUFS integrated (EBU R128, from
ffmpeg's `ebur128` filter), lowered if the true peak would pass -1.5 dBTP (no limiter or
compression, so the reciter's dynamics are untouched). EBU R128 measures in 400 ms
blocks, so each clip is measured with 0.4 s of digital silence on both sides (silence
falls under the -70 LUFS gate). Clips shorter than about 0.4 s measure up to about 2 LU
low, so they come out slightly louder than longer ones; the error depends on length,
not input level. The review sheet notes the gain of every clip and any peak limit.

## The review sheet

- `review.html`: per reciter and file, every sound found, its start and end in the
  original file, the item it became, the Arabic, and a player for the clip.
  Refused files are listed with their sounds and the advice.
- `review.csv`: the same rows with an empty `teacher_ok` column for the teacher.
- `missing.csv`: every item and voice still without a clip (also printed).
- `unmatched.csv`: mapping rows to fill in for files nothing was matched to.

## The section file

For each new clip the item's `audio` map gets `reciter id -> asset path`. Entries for
other reciters and for items without a new clip are kept; a refused file changes
nothing. Every map is rewritten in `--voices` order. The file keeps its key order,
Arabic as written (not escaped) and one-space indent, and is replaced atomically.
An item listed with a clip whose file is not in the app folder counts as missing.

## Tests

`tests/synth.py` generates every test signal at run time: sine tones and noise bursts
separated by digital silence. They are labelled synthetic, contain no speech, and
imitate no reciter. They prove matching, cutting, the count refusal, the JSON update,
the missing list, the clip format and loudness, and the review sheet. They do not prove
that real recitations cut cleanly: a reciter who runs letters together, breathes
loudly, or records over room noise will need the settings tuned on the real files, and
the teacher's check of every cut (R-07) is what makes the result safe to ship.

## Clips that answer at once

`trim_start.py` cuts the quiet before the reciter's voice, which a child feels as lag
after a tap. Run it on new clips, and with `--check` to list any that start late.
