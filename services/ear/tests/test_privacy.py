"""G-10: a child's clip is checked in memory, never written to disk or logs, and wiped.

Every clip sent here carries MARKER, a byte pattern placed in its audio data, so any
copy of the clip's bytes (raw, repr, hex or base64) can be searched for. The requests
cover the success path and every failure path: a malformed clip, a clip in the wrong
format, an oversized clip (declared and streamed), a too-slow upload, and failures that quote the clip in
their exception message. The clips are SYNTHETIC (see synth.py).
"""

from __future__ import annotations

import builtins
import gc
import io
import logging
import os
import pathlib
import sys
import tempfile
import weakref

import numpy as np
import pytest
from fastapi.testclient import TestClient

from ear import app as app_mod
from ear.app import check_buffer, create_app
from ear.logsetup import LOG_CONFIG, ScrubExceptions
from ear.scorer import Scored
from ear.verdict import RawScore
from ear.wav import to_wav_bytes
from marker import MARKER, assert_clean, marked_clip

# -- watching the process -----------------------------------------------------

_WATCHING = [False]
_EVENTS: list[tuple[str, str]] = []
_WRITE_FLAGS = os.O_WRONLY | os.O_RDWR | os.O_CREAT | os.O_APPEND | os.O_TRUNC
_FORBIDDEN = {
    "os.rename", "os.remove", "os.rmdir", "os.mkdir", "os.truncate", "os.symlink", "os.link",
    "shutil.copyfile", "shutil.copymode", "shutil.move", "tempfile.mkstemp", "tempfile.mkdtemp",
    "subprocess.Popen", "os.system", "os.exec", "os.posix_spawn", "os.spawn", "os.fork",
    "socket.connect", "socket.sendto", "socket.sendmsg", "urllib.Request",
}


def _audit(event: str, args: tuple) -> None:
    if not _WATCHING[0]:
        return
    if event == "open":
        path, mode, flags = (list(args) + [None, None, None])[:3]
        writing = (isinstance(mode, str) and any(c in mode for c in "wax+")) or (
            isinstance(flags, int) and flags & _WRITE_FLAGS)
        if writing:
            _EVENTS.append((event, str(path)))
    elif event in _FORBIDDEN:
        _EVENTS.append((event, repr(args)[:120]))


sys.addaudithook(_audit)  # process-wide and permanent; it only records while _WATCHING


class Records(logging.Handler):
    def __init__(self) -> None:
        super().__init__(logging.DEBUG)
        self.records: list[logging.LogRecord] = []
        self.setFormatter(logging.Formatter("%(levelname)s %(name)s %(message)s"))

    def emit(self, record: logging.LogRecord) -> None:
        self.records.append(record)

    def text(self) -> str:
        return "\n".join(self.format(r) for r in self.records)


@pytest.fixture
def watched(monkeypatch, tmp_path):
    """Empty TMPDIR and working folder, and every log record at DEBUG from every logger."""
    tmpdir, cwd = tmp_path / "tmpdir", tmp_path / "cwd"
    tmpdir.mkdir()
    cwd.mkdir()
    monkeypatch.setenv("TMPDIR", str(tmpdir))
    monkeypatch.setattr(tempfile, "tempdir", None)
    monkeypatch.chdir(cwd)
    handler = Records()
    root = logging.getLogger()
    saved = {name: logging.getLogger(name).level for name in ("", "ear", "uvicorn", "uvicorn.error",
                                                              "uvicorn.access", "fastapi", "starlette", "httpx")}
    root.addHandler(handler)
    for name in saved:
        logging.getLogger(name).setLevel(logging.DEBUG)
    try:
        yield handler, tmpdir, cwd
    finally:
        root.removeHandler(handler)
        for name, level in saved.items():
            logging.getLogger(name).setLevel(level)


def every_kind_of_request(client: TestClient) -> list:
    clip = marked_clip()
    sent = [
        ("good", clip, {}),
        ("malformed", b"RIFF" + MARKER * 20, {}),
        ("truncated", clip[:30] + MARKER, {}),
        ("wrong format", to_wav_bytes(np.zeros(4410, np.float32), 44100)[:44] + MARKER * 100, {}),
        ("oversized", MARKER * 10000, {}),
        ("oversized, streamed", iter([MARKER * 1500] * 10), {}),
        ("unknown item", clip, {"item": "nosuch"}),
        ("bad media type", clip, {"ctype": "application/octet-stream"}),
    ]
    out = []
    for name, data, kw in sent:
        r = client.post(f"/check?section=letters&item={kw.get('item', 'ba')}", content=data,
                        headers={"Content-Type": kw.get("ctype", "audio/wav")})
        out.append((name, r))
    return out


# -- the tests ------------------------------------------------------------------

def test_no_request_writes_a_file_starts_a_program_or_opens_a_connection(engine, watched):
    _, tmpdir, cwd = watched
    with TestClient(create_app(engine)) as client:
        _EVENTS.clear()
        _WATCHING[0] = True
        try:
            responses = every_kind_of_request(client)
        finally:
            _WATCHING[0] = False
    assert [n for n, r in responses if n == "good" and r.status_code == 200] == ["good"]
    assert _EVENTS == []
    assert list(tmpdir.iterdir()) == [] and list(cwd.iterdir()) == []


def test_file_apis_are_never_called_during_a_check(engine, watched, monkeypatch):
    calls: list[str] = []

    def spy(name, real):
        def wrapper(*args, **kwargs):
            calls.append(name)
            return real(*args, **kwargs)
        return wrapper

    with TestClient(create_app(engine)) as client:
        for mod, attr in ((builtins, "open"), (io, "open"), (os, "open"), (tempfile, "TemporaryFile"),
                          (tempfile, "NamedTemporaryFile"), (tempfile, "SpooledTemporaryFile"),
                          (tempfile, "mkstemp"), (tempfile, "mkdtemp"), (pathlib.Path, "open"),
                          (pathlib.Path, "write_bytes"), (pathlib.Path, "write_text")):
            monkeypatch.setattr(mod, attr, spy(f"{getattr(mod, '__name__', mod)}.{attr}", getattr(mod, attr)))
        responses = every_kind_of_request(client)
    assert dict(responses)["good"].status_code == 200
    assert calls == []


def test_logs_responses_and_output_never_contain_the_clip(engine, watched, capfd):
    handler, _, _ = watched
    with TestClient(create_app(engine)) as client:
        responses = every_kind_of_request(client)
    for name, r in responses:
        assert_clean(r.text, f"the response to the {name} request")
        assert set(r.json()) in ({"result", "confidence"}, {"error"})
    assert_clean(handler.text(), "the log records")
    out, err = capfd.readouterr()
    assert_clean(out + err, "stdout/stderr")


def test_request_log_line_has_no_body_query_or_address(engine, watched):
    handler, _, _ = watched
    with TestClient(create_app(engine)) as client:
        client.post("/check?section=letters&item=ba", content=marked_clip(), headers={"Content-Type": "audio/wav"})
    lines = [r.getMessage() for r in handler.records if r.name == "ear" and "/check" in r.getMessage()]
    assert len(lines) == 1 and lines[0].startswith("POST /check 200 ")
    assert "?" not in lines[0] and "letters" not in lines[0] and "testclient" not in lines[0]


class QuotingScorer:
    """Stands in for a library that puts the data it choked on into its error message."""
    name = "quoting"

    def knows(self, key):
        return True

    def score(self, samples, key, exclude_reciter=None):
        raise ValueError(f"cannot score {MARKER!r} {MARKER.hex()} {samples!r}")


def test_a_failure_that_quotes_the_clip_leaks_nothing(engine, watched, capfd, monkeypatch):
    handler, _, _ = watched
    monkeypatch.setattr(engine, "scorer", QuotingScorer())
    with TestClient(create_app(engine)) as client:
        r = client.post("/check?section=letters&item=ba", content=marked_clip(), headers={"Content-Type": "audio/wav"})
    assert (r.status_code, r.json()) == (500, {"error": "internal"})
    assert "ValueError" in handler.text()
    assert_clean(handler.text(), "the log records")
    assert_clean("".join(capfd.readouterr()), "stdout/stderr")


def test_a_parser_crash_that_quotes_the_raw_bytes_leaks_nothing(engine, watched, capfd, monkeypatch):
    handler, _, _ = watched

    def crash(data, rate):
        raise RuntimeError(f"bad input: {bytes(data)!r}")

    monkeypatch.setattr(app_mod, "parse_pcm16_mono", crash)
    with TestClient(create_app(engine)) as client:
        r = client.post("/check?section=letters&item=ba", content=marked_clip(), headers={"Content-Type": "audio/wav"})
    assert r.status_code == 500
    assert_clean(handler.text() + r.text + "".join(capfd.readouterr()), "logs, output or response")


def test_an_error_escaping_an_endpoint_is_logged_by_type_only(engine, watched, capfd):
    handler, _, _ = watched
    app = create_app(engine)

    @app.get("/boom")
    async def boom():
        raise RuntimeError(f"escaped with {MARKER!r}")

    with TestClient(app, raise_server_exceptions=False) as client:
        r = client.get("/boom")
    assert (r.status_code, r.json()) == (500, {"error": "internal"})
    assert "RuntimeError" in handler.text()
    assert_clean(handler.text() + "".join(capfd.readouterr()), "logs or output")


def test_a_slow_upload_is_refused_and_leaks_nothing(engine, watched, capfd, monkeypatch):
    # The 408 path: most of the marked clip, a pause past the deadline, then the rest.
    import asyncio
    import dataclasses

    import httpx

    handler, tmpdir, cwd = watched
    monkeypatch.setattr(engine, "config", dataclasses.replace(
        engine.config, clip=dataclasses.replace(engine.config.clip, read_seconds=0.2)))
    clip = marked_clip()

    async def slowly():
        yield clip[:-100]  # the marker sits just past the middle: this part holds it
        await asyncio.sleep(0.6)
        yield clip[-100:]

    async def send() -> httpx.Response:
        async with httpx.AsyncClient(transport=httpx.ASGITransport(app=create_app(engine)), base_url="http://ear") as c:
            return await c.post("/check?section=letters&item=ba", content=slowly(), headers={"Content-Type": "audio/wav"})

    r = asyncio.run(send())
    assert r.status_code == 408
    assert_clean(handler.text() + r.text + "".join(capfd.readouterr()), "logs, output or response")
    assert list(tmpdir.iterdir()) == [] and list(cwd.iterdir()) == []


def test_the_buffer_and_the_samples_are_wiped_after_the_check(engine, monkeypatch):
    seen = {}

    class Spy:
        name = "spy"

        def knows(self, key):
            return True

        def score(self, samples, key, exclude_reciter=None):
            seen["samples"] = samples
            seen["had_sound"] = bool(np.any(samples))
            return Scored(RawScore(0.5, 0.5))

    monkeypatch.setattr(engine, "scorer", Spy())
    clip = marked_clip()
    buf = bytearray(engine.config.clip.max_bytes)
    buf[:len(clip)] = clip
    check_buffer(engine, buf, len(clip), ("letters", "ba"))
    assert seen["had_sound"]
    assert not any(buf)
    assert not np.any(seen["samples"])


def test_the_buffer_is_wiped_when_parsing_fails(engine):
    buf = bytearray(b"RIFF" + MARKER * 10)
    with pytest.raises(Exception):
        check_buffer(engine, buf, len(buf), ("letters", "ba"))
    assert not any(buf)


def test_no_reference_to_the_samples_survives_the_request(engine, monkeypatch):
    refs: list[weakref.ref] = []

    class Spy:
        name = "spy"

        def knows(self, key):
            return True

        def score(self, samples, key, exclude_reciter=None):
            refs.append(weakref.ref(samples))
            return Scored(RawScore(0.9, 0.9))

    monkeypatch.setattr(engine, "scorer", Spy())
    with TestClient(create_app(engine)) as client:
        r = client.post("/check?section=letters&item=ba", content=marked_clip(), headers={"Content-Type": "audio/wav"})
        assert r.status_code == 200
        gc.collect()
        assert len(refs) == 1 and refs[0]() is None


def test_the_server_runs_without_access_log_and_scrubs_every_handler():
    from ear.__main__ import server_options

    opts = server_options()
    assert opts["access_log"] is False and opts["log_config"] is LOG_CONFIG
    assert LOG_CONFIG["loggers"]["uvicorn.access"]["handlers"] == []
    assert all("scrub" in h.get("filters", []) for h in LOG_CONFIG["handlers"].values())


def test_scrub_filter_removes_tracebacks_and_their_messages():
    record = None
    try:
        raise ValueError(f"oops {MARKER!r}")
    except ValueError:
        record = logging.LogRecord("x", logging.ERROR, __file__, 1, "failed", None, sys.exc_info())
    ScrubExceptions().filter(record)
    text = logging.Formatter().format(record)
    assert "ValueError" in text and "Traceback" not in text
    assert_clean(text, "a scrubbed record")
