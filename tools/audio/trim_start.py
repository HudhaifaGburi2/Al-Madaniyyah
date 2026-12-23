"""Cut the quiet before the reciter's voice from clips, so a tapped letter answers at once.

    python tools/audio/trim_start.py app/assets/audio/bab1-lesson* app/assets/audio/titles

Needs ffmpeg and numpy. The voice starts at the first 5 ms louder than 2% of the clip's
loudest part (a breathy letter such as faa starts softly, and that breath is kept). 25 ms
before it is kept. Changed clips are encoded again at 96 kbit/s to lose nothing audible. A clip that already starts at once is left alone. Use --check to only
list the clips that start late.
"""

import argparse
import pathlib
import subprocess
import sys
import tempfile

import numpy as np

KEEP_MS = 25
LATE_MS = 60


def onset_ms(path):
    raw = subprocess.run(
        ["ffmpeg", "-v", "error", "-i", str(path), "-f", "s16le", "-ac", "1", "-ar", "16000", "-"],
        capture_output=True, check=True,
    ).stdout
    x = np.frombuffer(raw, np.int16).astype(float)
    level = np.sqrt((x[: len(x) // 80 * 80].reshape(-1, 80) ** 2).mean(1))
    limit = 0.02 * level.max()
    # Four frames in a row, so a click is not taken for the voice.
    loud = level > limit
    for i in range(len(loud) - 3):
        if loud[i : i + 4].all():
            return i * 5
    return 0


def trim(path, start_ms):
    with tempfile.TemporaryDirectory() as tmp:
        out = pathlib.Path(tmp) / path.name
        subprocess.run(
            ["ffmpeg", "-v", "error", "-i", str(path), "-af",
             f"atrim=start={start_ms / 1000:.3f},asetpts=PTS-STARTPTS,afade=t=in:d=0.01",
             "-c:a", "aac", "-b:a", "96k", "-movflags", "+faststart", str(out)],
            check=True,
        )
        path.write_bytes(out.read_bytes())


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("folders", nargs="+", type=pathlib.Path)
    ap.add_argument("--check", action="store_true")
    args = ap.parse_args()
    late = 0
    for path in sorted(p for f in args.folders for p in f.glob("*.m4a")):
        ms = onset_ms(path)
        if ms <= LATE_MS:
            continue
        late += 1
        if args.check:
            print(f"{path}: {ms} ms")
        else:
            trim(path, ms - KEEP_MS)
            print(f"{path.name}: {ms} -> {onset_ms(path)} ms")
    return 1 if args.check and late else 0


if __name__ == "__main__":
    sys.exit(main())
