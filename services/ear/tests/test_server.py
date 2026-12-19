"""End to end: the real server (`python -m ear`, its own logging config) in a separate
process, watched by an audit hook, with an empty TMPDIR and working folder.

Good and bad requests carrying MARKER go over a real socket. Afterwards the server's
whole output must be free of the clip's bytes and of any file write, program start or
outbound connection, and both folders must still be empty. SYNTHETIC clips only.
"""

from __future__ import annotations

import contextlib
import os
import signal
import socket
import subprocess
import sys
import time
from dataclasses import dataclass, field
from pathlib import Path

import httpx
import numpy as np
import pytest

from ear.wav import to_wav_bytes
from marker import MARKER, assert_clean, marked_clip

SERVICE_DIR = Path(__file__).resolve().parents[1]

WATCHED_SERVER = r"""
import os, sys, runpy
FLAGS = os.O_WRONLY | os.O_RDWR | os.O_CREAT | os.O_APPEND | os.O_TRUNC
BAD = {"os.rename", "os.remove", "os.rmdir", "os.mkdir", "os.truncate", "os.symlink", "os.link",
       "shutil.copyfile", "shutil.move", "tempfile.mkstemp", "tempfile.mkdtemp", "subprocess.Popen",
       "os.system", "os.exec", "os.posix_spawn", "os.spawn", "os.fork", "socket.connect",
       "socket.sendto", "socket.sendmsg"}
def hook(event, args):
    if event == "open":
        path, mode, flags = (list(args) + [None] * 3)[:3]
        if (isinstance(mode, str) and any(c in mode for c in "wax+")) or (isinstance(flags, int) and flags & FLAGS):
            os.write(2, ("AUDIT-VIOLATION open %s\n" % (path,)).encode())
    elif event in BAD:
        os.write(2, ("AUDIT-VIOLATION %s\n" % event).encode())
sys.addaudithook(hook)
sys.argv = ["ear"]
runpy.run_module("ear", run_name="__main__", alter_sys=True)
"""


@dataclass
class Server:
    base: str
    port: int
    output: str = ""
    folders: list[Path] = field(default_factory=list)


def free_port() -> int:
    with socket.socket() as s:
        s.bind(("127.0.0.1", 0))
        return s.getsockname()[1]


@contextlib.contextmanager
def watched_server(refs_dir: Path, tmp_path: Path):
    tmpdir, cwd = tmp_path / "tmpdir", tmp_path / "cwd"
    tmpdir.mkdir()
    cwd.mkdir()
    port = free_port()
    env = {
        "PATH": os.environ.get("PATH", ""), "PYTHONPATH": str(SERVICE_DIR), "PYTHONDONTWRITEBYTECODE": "1",
        "TMPDIR": str(tmpdir), "HOME": str(cwd), "PORT": str(port), "HOST": "127.0.0.1",
        "EAR_REFS_DIR": str(refs_dir),
    }
    proc = subprocess.Popen([sys.executable, "-c", WATCHED_SERVER], cwd=cwd, env=env,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    srv = Server(base=f"http://127.0.0.1:{port}", port=port, folders=[tmpdir, cwd])
    try:
        deadline = time.time() + 30
        while True:
            try:
                if httpx.get(f"{srv.base}/healthz", timeout=1).status_code == 200:
                    break
            except httpx.HTTPError:
                pass
            if time.time() > deadline or proc.poll() is not None:
                proc.kill()
                pytest.fail("server did not start: " + proc.communicate()[0].decode(errors="replace"))
            time.sleep(0.2)
        yield srv
    finally:
        if proc.poll() is None:
            proc.send_signal(signal.SIGINT)
        srv.output = proc.communicate(timeout=30)[0].decode("utf-8", "replace")


def test_real_server_keeps_no_trace_of_the_clip(refs_dir, tmp_path):
    with watched_server(refs_dir, tmp_path) as srv:
        url = f"{srv.base}/check?section=letters&item=ba"
        h = {"Content-Type": "audio/wav"}
        good = httpx.post(url, content=marked_clip(), headers=h, timeout=30)
        others = [
            httpx.post(url, content=b"RIFF" + MARKER * 20, headers=h, timeout=30),
            httpx.post(url, content=to_wav_bytes(np.zeros(4410, np.float32), 44100)[:44] + MARKER * 50,
                       headers=h, timeout=30),
            httpx.post(url, content=MARKER * 10000, headers=h, timeout=30),
            httpx.post(url, content=iter([MARKER * 1500] * 10), headers=h, timeout=30),
        ]
        with socket.create_connection(("127.0.0.1", srv.port)) as s:  # not even HTTP
            s.sendall(MARKER * 40 + b"\r\n\r\n")
            s.settimeout(5)
            with contextlib.suppress(OSError):
                s.recv(1024)

    assert good.status_code == 200 and set(good.json()) == {"result", "confidence"}
    assert [r.status_code for r in others] == [422, 415, 413, 413]
    for r in [good, *others]:
        assert_clean(r.text, "a response")
    out = srv.output
    assert "ear ready: 21 reference clips" in out, out
    assert "POST /check 200" in out and "POST /check 413" in out
    assert "AUDIT-VIOLATION" not in out, out
    assert "Traceback" not in out
    assert_clean(out, "the server's output")
    for folder in srv.folders:
        assert list(folder.iterdir()) == [], f"{folder} is not empty"
