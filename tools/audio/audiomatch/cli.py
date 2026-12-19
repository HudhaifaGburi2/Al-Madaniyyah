"""Command line: match reciter recordings to a section's items.

Exit status: 0 when every item has a clip from every voice and nothing needs a look;
1 when the run finished but something is listed for attention (refused, unmatched,
conflicting, missing, or a one-item file that may hold a repeat); 2 when the input could not be used.
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

from . import discover as disc
from . import media, pipeline, review
from .cutting import CutSettings
from .media import EncodeSettings, MediaError
from .section import SAFE_ID, Section, SectionError


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(
        prog="python -m audiomatch",
        description="Match reciter recordings to a section's items, cut long files at silences, "
                    "write one m4a clip per item and reciter, and update the section's audio maps.",
    )
    p.add_argument("section", type=Path, help="the section JSON file (docs/content-format.md)")
    p.add_argument("--reciter", action="append", default=[], metavar="ID=FOLDER", required=True,
                   help="a reciter id and the folder of their recordings; repeat for each reciter")
    p.add_argument("--voices", metavar="ID,ID,...",
                   help="every reciter the app should have, default voice first (D-10); "
                        "the order of each audio map. Default: the --reciter ids in the order given")
    p.add_argument("--app-dir", type=Path, required=True,
                   help="the Flutter app folder; asset paths in the JSON are relative to it")
    p.add_argument("--asset-dir", help="clip folder relative to --app-dir (default assets/audio/<section id>)")
    p.add_argument("--mapping", type=Path, help="CSV mapping file names to items or pages (see README)")
    p.add_argument("--review-dir", type=Path, help="where the review sheet goes (default audio-review/<section id>)")
    p.add_argument("--ear-refs", type=Path, help="also write 16 kHz WAV copies here for the ear service")
    p.add_argument("--out-json", type=Path, help="write the updated section here instead of in place")
    p.add_argument("--dry-run", action="store_true", help="find and match the cuts, write only the review sheet")
    p.add_argument("--name", default="{item}-{reciter}.m4a",
                   help="clip file name template; fields {item}, {reciter}, {section} (default %(default)s)")

    c = p.add_argument_group("cutting at silences")
    d = CutSettings()
    c.add_argument("--silence-db", type=float, default=d.silence_db,
                   help="silence is this many dB below the loudest moment of the file (default %(default)s)")
    c.add_argument("--min-gap", type=float, default=d.min_gap,
                   help="seconds of silence that separate two items (default %(default)s)")
    c.add_argument("--min-sound", type=float, default=d.min_sound,
                   help="shorter sounds are clicks or breaths, not items (default %(default)s)")
    c.add_argument("--pad", type=float, default=d.pad,
                   help="seconds kept before and after each sound (default %(default)s)")

    e = p.add_argument_group("clips")
    ed = EncodeSettings()
    e.add_argument("--lufs", type=float, default=ed.target_lufs,
                   help="loudness of every clip, EBU R128 integrated (default %(default)s)")
    e.add_argument("--true-peak", type=float, default=ed.max_true_peak_dbtp,
                   help="highest true peak in dBTP (default %(default)s)")
    e.add_argument("--bitrate", default=ed.bitrate, help="AAC bitrate (default %(default)s)")
    return p


def _fail(msg: str) -> int:
    print(f"error: {msg}", file=sys.stderr)
    return 2


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)

    reciters: dict[str, Path] = {}
    for spec in args.reciter:
        rid, sep, folder = spec.partition("=")
        if not sep or not rid or not folder:
            return _fail(f"--reciter wants ID=FOLDER, got {spec!r}")
        if not SAFE_ID.match(rid):
            return _fail(f"reciter id {rid!r}: use letters, digits, '.', '_' or '-'")
        if rid in reciters:
            return _fail(f"reciter {rid} given twice")
        path = Path(folder)
        if not path.is_dir():
            return _fail(f"{rid}: no folder {folder}")
        reciters[rid] = path

    voices = [v.strip() for v in args.voices.split(",")] if args.voices else list(reciters)
    if len(set(voices)) != len(voices) or not all(SAFE_ID.match(v) for v in voices):
        return _fail("--voices must be distinct reciter ids")
    if not set(reciters) <= set(voices):
        return _fail(f"--voices must include every --reciter id ({', '.join(reciters)})")
    if "{item}" not in args.name or "{reciter}" not in args.name or not args.name.endswith(".m4a"):
        return _fail("--name must contain {item} and {reciter} and end with .m4a")
    if not args.app_dir.is_dir():
        return _fail(f"--app-dir {args.app_dir} is not a folder")

    try:
        media.require_ffmpeg()
        section = Section.load(args.section)
    except (MediaError, SectionError) as e:
        return _fail(str(e))

    mapping: list[disc.MappingRow] = []
    if args.mapping:
        try:
            mapping, errors = disc.read_mapping(args.mapping)
        except OSError as e:
            return _fail(f"cannot read {args.mapping}: {e.strerror}")
        if errors:
            return _fail("; ".join(errors))

    asset_dir = (args.asset_dir or f"assets/audio/{section.id}").strip("/")
    places = pipeline.Places(app_dir=args.app_dir, asset_dir=asset_dir, ear_refs=args.ear_refs)
    settings = pipeline.Settings(
        cut=CutSettings(silence_db=args.silence_db, min_gap=args.min_gap, min_sound=args.min_sound, pad=args.pad),
        encode=EncodeSettings(target_lufs=args.lufs, max_true_peak_dbtp=args.true_peak, bitrate=args.bitrate),
        name_template=args.name,
    )

    found = disc.discover(section, reciters, mapping)
    result = pipeline.run(section, voices, found, places, settings, dry_run=args.dry_run)

    written_json = None
    if not args.dry_run:
        written_json = section.write(args.out_json)
    review_dir = args.review_dir or Path("audio-review") / section.id
    sheets = review.write(result, review_dir)

    _print_summary(result, sheets, written_json)
    return 0 if result.complete else 1


def _print_summary(result: pipeline.Result, sheets: dict[str, Path], written_json: Path | None) -> None:
    s, d = result.section, result.discovery
    out = print
    voices = ", ".join(f"{v} (default)" if i == 0 else v for i, v in enumerate(result.voices))
    out(f"Section {s.id}: {len(s.items())} items on {len(s.pages)} pages. Voices: {voices}.")
    clips = sum(1 for c in result.cuts if c.status == "clip")
    out(f"{'Clips that would be written' if result.dry_run else 'Clips written'}: {clips}")
    for title, lines in (("Mapping problems", d.errors), ("Files that could not be read", result.failures)):
        if lines:
            out(f"{title}:")
            for x in lines:
                out(f"  {x}")
    if result.to_listen:
        out("Cut, but listen first (one item, more than one sound):")
        for x in result.to_listen:
            out(f"  {x}")
    if result.refusals:
        out("Refused, not cut (the number of sounds is not the number of items):")
        for r in result.refusals:
            out(f"  {r.reciter}/{r.file}: found {r.found} sound(s) for {len(r.items)} item(s)")
            for h in r.hints:
                out(f"    - {h}")
    if d.unmatched:
        out("Files with no match (add them to a mapping CSV; template in unmatched.csv):")
        for u in d.unmatched:
            out(f"  {u.reciter}/{u.rel}")
    if d.conflicts:
        out("Items claimed by more than one file (none of them used):")
        for c in d.conflicts:
            out(f"  {c.reciter}: {c.item} <- {', '.join(c.files)}")
    if result.missing:
        out(f"Items still without a clip ({len(result.missing)}):")
        for m in result.missing:
            out(f"  {m.page}  {m.item}  {m.text}  {m.reciter}: {m.reason}")
    else:
        out("Every item has a clip from every voice.")
    for w in result.warnings:
        out(f"Note: {w}")
    out(f"Review sheet: {sheets['html']} (and review.csv, missing.csv, unmatched.csv beside it)")
    if written_json is not None:
        out(f"Section updated: {written_json}")
    else:
        out("Dry run: no clips and no section file were written.")
