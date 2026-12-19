from __future__ import annotations

import json
import shutil
import subprocess
import sys
from pathlib import Path

import pytest

TOOL_DIR = Path(__file__).resolve().parents[1]
REPO_ROOT = TOOL_DIR.parents[1]
SAMPLE = REPO_ROOT / "app" / "assets" / "content" / "sample-letters.json"

sys.path.insert(0, str(TOOL_DIR))
sys.path.insert(0, str(Path(__file__).resolve().parent))

needs_ffmpeg = pytest.mark.skipif(shutil.which("ffmpeg") is None, reason="ffmpeg is not installed")


@pytest.fixture
def sample_section(tmp_path: Path) -> Path:
    """A copy of the app's sample section in tmp_path. The repo's file is only read."""
    dst = tmp_path / "content" / "sample-letters.json"
    dst.parent.mkdir(parents=True)
    shutil.copyfile(SAMPLE, dst)
    return dst


@pytest.fixture
def small_section(tmp_path: Path) -> Path:
    """Two pages of three letters, in the same format as the app's content."""
    data = {
        "format": 1, "id": "mini", "order": 1, "title": {"ar": "تجربة"}, "sample": True,
        "source": {"kind": "sample", "note": "test"},
        "pages": [
            {"id": "m1", "number": 1, "items": [
                {"id": "alif", "text": "ا", "kind": "letter", "names": {"en": "Alif", "ar": "ألف"}},
                {"id": "ba", "text": "ب", "kind": "letter", "names": {"en": "Ba", "ar": "باء"}},
                {"id": "ta", "text": "ت", "kind": "letter", "names": {"en": "Ta", "ar": "تاء"}},
            ]},
            {"id": "m2", "number": 2, "items": [
                {"id": "ha", "text": "ه", "kind": "letter", "names": {"en": "Ha", "ar": "هاء"}},
                {"id": "hha", "text": "ح", "kind": "letter", "names": {"en": "Ḥa", "ar": "حاء"}},
                {"id": "tta", "text": "ط", "kind": "letter", "names": {"en": "Ṭa", "ar": "طاء"}},
            ]},
        ],
    }
    dst = tmp_path / "content" / "mini.json"
    dst.parent.mkdir(parents=True, exist_ok=True)
    dst.write_text(json.dumps(data, ensure_ascii=False, indent=1), encoding="utf-8")
    return dst


@pytest.fixture
def app_dir(tmp_path: Path) -> Path:
    d = tmp_path / "app"
    d.mkdir()
    return d


def probe(path: Path) -> dict:
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries",
         "stream=codec_name,profile,sample_rate,channels:format=format_name,duration",
         "-of", "json", str(path)], capture_output=True, check=True, text=True).stdout
    data = json.loads(out)
    s = data["streams"][0]
    return {"codec": s["codec_name"], "profile": s.get("profile"), "rate": int(s["sample_rate"]),
            "channels": s["channels"], "format": data["format"]["format_name"],
            "duration": float(data["format"]["duration"])}
