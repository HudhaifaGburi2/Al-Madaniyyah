"""Makes the tutor's voice files once, before release, with Eleven v4: from ElevenLabs
when ELEVENLABS_API_KEY is set, or else through OpenRouter.

    python -m tutor.record --samples              one short clip in each voice
    python -m tutor.record --samples VOICE_ID     the same with any ElevenLabs voice
    python -m tutor.record --voice talia          every clip, then voice.zip

The app then plays files: no key in the app, no wait, no internet, and no child's name
sent anywhere. A teacher listens to every file before it ships (G-17). Files already in
DIR are kept, so a run can be repeated after deleting only the bad ones.

Each line is cut where the name goes, so one recording serves every child:
    draw.m.ba.1.mp3        "ارسم حرف الباء"
    names/muhammad.mp3     "يا محمد"
clips() gives the order to play them in.
"""

from __future__ import annotations

import argparse
import os
import re
import sys
import time
import zipfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import httpx

from .curriculum import LETTERS
from .lines import FORMS, LINES, Line
from .names import NAMES
from .prompts import PROMPTS

OPENROUTER = "https://openrouter.ai/api/v1/audio/speech"
OPENROUTER_VOICES = ("sarah", "matilda", "george")
ELEVENLABS = "https://api.elevenlabs.io/v1/text-to-speech/"
# ElevenLabs' own replacements for those three, which stop working on 31 December 2026.
ELEVENLABS_VOICES = {"talia": "OZ0L6eISlOejga3XjDFt", "maisie": "QtY3JBOUKEB5xzrRfOKc", "eldrin": "6WwXjDDEMyNmFG95zycZ"}
_VOICE_ID = re.compile(r"[A-Za-z0-9]{20}")
OUT = Path("/tmp/voice")
# What the service lets anyone download: it holds nothing private and costs nothing.
DOWNLOAD = re.compile(r"sample-[A-Za-z0-9]{1,20}\.mp3|voice\.zip")
_MARK = "\u0000"


def _pieces(line: Line, letter: str | None, form: str) -> list[str]:
    """The sentence's fixed pieces, with _MARK where the name is spoken."""
    after = next((x.after_harf for x in LETTERS if x.id == letter), "")
    text = line.text(form).replace("{letter}", after)
    out: list[str] = []
    for i, part in enumerate(text.split("{ya_name}")):
        if i:
            out.append(_MARK)
        part = re.sub(r"^[\s،.؟!]+", "", part)
        part = re.sub(r"[\s،]+$", "", part)
        if part:
            out.append(part)
    return out


def clips(line_id: str, letter: str | None, form: str, name: str | None) -> list[str]:
    """The files to play, in order. A child whose name has no recording just doesn't hear it."""
    line = LINES[line_id]
    form = form if line.f else "m"
    base = ".".join(x for x in (line_id, form, letter if line.needs_letter else None) if x)
    out, n = [], 0
    for piece in _pieces(line, letter, form):
        if piece == _MARK:
            if name:
                out.append(f"names/{name}.mp3")
        else:
            n += 1
            out.append(f"{base}.{n}.mp3")
    return out


# Lines only the server's own session says; the app does not, so they are not paid for.
NOT_IN_APP = frozenset({"repeat", "draw_again", "try_again", "review", "this_is", "how_many", "only_qaida",
                        "grown_up", "not_heard", "fam_read", "fam_bye"})


def script() -> dict[str, str]:
    """file name -> the words to record."""
    out: dict[str, str] = {}
    for line in LINES.values():
        if line.id in NOT_IN_APP:
            continue
        for form in FORMS if line.f else ("m",):
            for letter in [x.id for x in LETTERS] if line.needs_letter else [None]:
                words = [p for p in _pieces(line, letter, form) if p != _MARK]
                out.update(zip(clips(line.id, letter, form, None), words, strict=True))
    for key, texts in PROMPTS.items():
        for language, words in zip(("ar", "en"), texts, strict=True):
            out[f"prompts/{language}/{key}.mp3"] = words
    return out | {f"names/{file}.mp3": f"يَا {name}!" for file, name in NAMES.items()}


def _ask(client: httpx.Client, words: str, voice: str) -> httpx.Response:
    language = "ar" if re.search("[ء-ي]", words) else "en"
    if key := os.environ.get("ELEVENLABS_API_KEY"):
        return client.post(ELEVENLABS + ELEVENLABS_VOICES.get(voice, voice), headers={"xi-api-key": key},
                           params={"output_format": "mp3_44100_128"},
                           json={"text": words, "model_id": "eleven_v4", "language_code": language})
    return client.post(OPENROUTER, headers={"Authorization": f"Bearer {os.environ['OPENROUTER_API_KEY']}"}, json={
        "model": "elevenlabs/eleven-v4", "input": words, "voice": voice, "response_format": "mp3",
        "provider": {"options": {"elevenlabs": {"language_code": language}}}})


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(prog="tutor.record")
    p.add_argument("--voice", help="record everything in this voice, then zip it")
    p.add_argument("--samples", nargs="*", metavar="VOICE", help="one short clip in each voice, to choose from")
    p.add_argument("--out", type=Path, default=OUT)
    p.add_argument("--dry-run", action="store_true", help="only write script.tsv, for the teacher or a human reader")
    a = p.parse_args(argv)
    clips_ = script()
    if a.dry_run:
        a.out.mkdir(parents=True, exist_ok=True)
        (a.out / "script.tsv").write_text("".join(f"{f}\t{t}\n" for f, t in clips_.items()), "utf-8")
        print(f"{len(clips_)} files, {sum(map(len, clips_.values()))} characters, "
              f"{sum(map(len, set(clips_.values())))} to pay for")
        return 0
    if (a.samples is None) == (a.voice is None):
        p.error("choose --samples or --voice")
    direct = bool(os.environ.get("ELEVENLABS_API_KEY"))
    if not direct and not os.environ.get("OPENROUTER_API_KEY"):
        print("needs ELEVENLABS_API_KEY or OPENROUTER_API_KEY", file=sys.stderr)
        return 2
    known = tuple(ELEVENLABS_VOICES) if direct else OPENROUTER_VOICES
    wanted = [a.voice] if a.samples is None else a.samples or list(known)
    for v in wanted:
        if v not in known and not (direct and _VOICE_ID.fullmatch(v)):
            p.error(f"unknown voice {v}: choose {', '.join(known)}" + (" or a voice ID" if direct else ""))
    print("Recording with", "ElevenLabs" if direct else "OpenRouter", flush=True)
    if a.samples is not None:
        sample = " ".join((clips_["praise.m.1.mp3"], clips_["names/muhammad.mp3"], clips_["praise.m.2.mp3"]))
        todo = [(a.out / f"sample-{v}.mp3", sample, v) for v in wanted]
    else:
        # The same words are paid for once and copied to every file that needs them.
        first: dict[str, str] = {}
        for f, words in clips_.items():
            first.setdefault(words, f)
        todo = [(a.out / a.voice / f, words, a.voice) for words, f in first.items()]
    failures: list[str] = []

    def one(client: httpx.Client, path: Path, words: str, voice: str) -> None:
        if failures or path.exists():
            return
        for wait in (2, 8, 20, 0):
            try:
                r = _ask(client, words, voice)
            except httpx.HTTPError as e:
                problem = type(e).__name__
            else:
                if r.status_code == 200 and r.headers.get("content-type", "").startswith("audio/"):
                    path.parent.mkdir(parents=True, exist_ok=True)
                    part = path.with_suffix(".part")
                    part.write_bytes(r.content)
                    part.replace(path)
                    return
                problem = f"{r.status_code} {r.text[:200]}"
                if r.status_code not in (408, 429) and r.status_code < 500:
                    break
            time.sleep(wait)
        failures.append(f"{path.name}: {problem}")

    with httpx.Client(timeout=90) as client, ThreadPoolExecutor(2 if direct else 4) as pool:
        for n, _ in enumerate(pool.map(lambda t: one(client, *t), todo), 1):
            if n % 25 == 0:
                print(f"{n} of {len(todo)}", flush=True)
    if failures:
        print(failures[0], "Stopped. Run it again to go on from here.", sep="\n", file=sys.stderr)
        return 1
    if a.samples is not None:
        print("Ready:", *(f"/voice/{path.name}" for path, *_ in todo))
        return 0
    part = a.out / "voice.part"
    with zipfile.ZipFile(part, "w") as z:
        for file in clips_:
            z.write(a.out / a.voice / first[clips_[file]], file)
    part.replace(a.out / "voice.zip")
    print("Ready: /voice/voice.zip")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
