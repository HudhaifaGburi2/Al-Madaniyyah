"""Page pictures for the page screen, rendered from the package's PDF with pdftoppm.

Each picture is the printed page only (the PDF's TrimBox: no bleed or crop marks), so the
item boxes, which are fractions of that same rectangle, line up with it. Default size:
1600 pixels wide, WebP quality 80. A phone shows a page about 1080 to 1290 pixels wide,
so 1600 stays sharp at full width and when zoomed in a little. The synthetic test pages
are about 20 KB each; real illustrated pages will be larger and should be measured.
"""
from __future__ import annotations

import shutil
import subprocess
import tempfile
from pathlib import Path

DEFAULT_WIDTH = 1600
DEFAULT_QUALITY = 80


class RenderError(RuntimeError):
    pass


def pdftoppm_path() -> str:
    exe = shutil.which("pdftoppm")
    if not exe:
        raise RenderError("pdftoppm is not installed (Debian/Ubuntu: apt install poppler-utils; macOS: brew install poppler). "
                          "Or run with --no-images.")
    return exe


def render_page(pdf: Path, page_number: int, trim_in_media: tuple[float, float, float, float], out: Path,
                width_px: int = DEFAULT_WIDTH, quality: int = DEFAULT_QUALITY) -> tuple[int, int]:
    """Render one PDF page's trim box to a WebP file. Returns the picture's pixel size."""
    from PIL import Image

    x, y, w, h = trim_in_media
    dpi = width_px * 72.0 / w
    px = lambda v: int(round(v * dpi / 72.0))  # noqa: E731
    height_px = px(h)
    with tempfile.TemporaryDirectory() as tmp:
        prefix = Path(tmp) / "page"
        cmd = [pdftoppm_path(), "-f", str(page_number), "-l", str(page_number), "-r", f"{dpi:.4f}",
               "-x", str(px(x)), "-y", str(px(y)), "-W", str(width_px), "-H", str(height_px),
               "-png", "-singlefile", str(pdf), str(prefix)]
        res = subprocess.run(cmd, capture_output=True, text=True)
        png = prefix.with_suffix(".png")
        if res.returncode != 0 or not png.exists():
            raise RenderError(f"pdftoppm failed on page {page_number}: {res.stderr.strip()}")
        with Image.open(png) as im:
            im = im.convert("RGB")
            if im.size != (width_px, height_px):
                im = im.resize((width_px, height_px), Image.LANCZOS)
            out.parent.mkdir(parents=True, exist_ok=True)
            im.save(out, "WEBP", quality=quality, method=6)
            return im.size
