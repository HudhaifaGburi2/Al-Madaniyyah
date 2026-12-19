"""Shared helpers. Every test writes to pytest's tmp_path, never into app/."""
from __future__ import annotations

import shutil
import sys
from pathlib import Path

import pytest

HERE = Path(__file__).resolve().parent
FIXTURES = HERE / "fixtures"
sys.path.insert(0, str(FIXTURES))
sys.path.insert(0, str(HERE.parent))

import make_fixtures  # noqa: E402
from importer.pipeline import Options, build, write  # noqa: E402

MAIN = FIXTURES / "synthetic-package"
R05 = FIXTURES / "synthetic-r05"
CONFIG = FIXTURES / "synthetic.toml"
TITLE = "اختبار مصطنع"


def make_options(tmp: Path, package: Path = MAIN, **kw) -> Options:
    app = kw.pop("app", tmp / "app")
    base = dict(package=package, section_id="synthetic-test", order=1, title_ar=TITLE,
                out=app / "assets" / "content" if app else None, app_root=app, report_dir=tmp / "reports",
                config=CONFIG, date="2026-12-19")
    base.update(kw)
    return Options(**base)


def run_import(tmp: Path, package: Path = MAIN, **kw):
    """Build and write one import into tmp. Returns (result, written, options)."""
    opts = make_options(tmp, package, **kw)
    result = build(opts)
    written = write(result, opts)
    return result, written, opts


def items(section: dict) -> list[dict]:
    return [i for p in section["pages"] for i in p["items"]]


def report_items(report: dict) -> list[dict]:
    return [i for p in report["pages"] for i in p["items"]]


def copy_package(src: Path, dst: Path, without_pdf: bool = False) -> Path:
    shutil.copytree(src, dst)
    if without_pdf:
        for p in dst.glob("*.pdf"):
            p.unlink()
    return dst


@pytest.fixture(scope="session")
def main_import(tmp_path_factory):
    """The main synthetic package imported once with its config, PDF and pictures."""
    tmp = tmp_path_factory.mktemp("main")
    return run_import(tmp)
