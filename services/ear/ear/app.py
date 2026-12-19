"""The ear's HTTP service.

POST /check?section=<id>&item=<id>   body: the clip, 16 kHz mono 16-bit PCM WAV
  -> 200 {"result": "right" | "close" | "couldnt_hear", "confidence": 0.0-1.0}

Privacy by construction (G-10). The clip:
- is read from the request into one fixed-size buffer, refused past the size limit;
- is parsed in memory (ear/wav.py), never handed to a file, temporary file or other
  program, never logged, never echoed in a response;
- is wiped where we hold it: our buffer and the sample array are overwritten with
  zeros as soon as the check ends, success or failure. Copies made on the way (the
  server's body chunks, the filtered audio and spectra in ear/features.py) are
  dropped, not overwritten: Python cannot clear them (README, "Honest limits").
  No reference to any of them is kept.
HTTPS is terminated by the host (Cloud Run) in front of this process.
"""

from __future__ import annotations

import asyncio

import logging
import os
import time
from pathlib import Path

import numpy as np
from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from starlette.concurrency import run_in_threadpool

from . import config as cfg_mod
from . import refs as refs_mod
from .engine import Engine
from .logsetup import safe
from .refs import SAFE_ID, ItemKey
from .verdict import Verdict
from .wav import WavError, parse_pcm16_mono

log = logging.getLogger("ear")

WAV_TYPES = {"audio/wav", "audio/x-wav", "audio/wave", "audio/vnd.wave"}

TELEMETRY_OFF = {
    "tracing": False, "metrics": False, "logs": False,
    "operation_spans": False, "auto_configure": False,
}


def _error(status: int, code: str) -> JSONResponse:
    return JSONResponse({"error": code}, status_code=status, headers={"Cache-Control": "no-store"})


def wipe(buf: bytearray) -> None:
    buf[:] = bytes(len(buf))


def check_buffer(engine: Engine, buf: bytearray, length: int, key: ItemKey) -> Verdict:
    """Parse and check the clip held in buf[:length]. Wipes buf and the samples before
    returning or raising."""
    try:
        with memoryview(buf) as view:
            samples = parse_pcm16_mono(view[:length], engine.config.clip.sample_rate)
        try:
            return engine.check(samples, key).verdict
        finally:
            samples.fill(0.0)
            del samples
    finally:
        wipe(buf)


class PrivateRequestLog:
    """One log line per request: method, path, status, milliseconds. Never the query,
    headers, client address or body. Anything an endpoint fails to catch is caught
    here and logged by type only, so no traceback reaches the server's error log."""

    def __init__(self, app):  # type: ignore[no-untyped-def]
        self.app = app

    async def __call__(self, scope, receive, send):  # type: ignore[no-untyped-def]
        if scope["type"] != "http":
            await self.app(scope, receive, send)
            return
        start = time.perf_counter()
        state = {"status": 500, "started": False}

        async def send_logged(message):  # type: ignore[no-untyped-def]
            if message["type"] == "http.response.start":
                state["status"] = message["status"]
                state["started"] = True
            await send(message)

        try:
            await self.app(scope, receive, send_logged)
        except Exception as e:  # noqa: BLE001 - the point is to stop every traceback
            log.error("request failed: %s", type(e).__name__)
            if not state["started"]:
                await _error(500, "internal")(scope, receive, send_logged)
        finally:
            ms = (time.perf_counter() - start) * 1000
            log.info("%s %s %s %.0fms", scope.get("method", "?"), safe(scope.get("path", "")), state["status"], ms)


def create_app(engine: Engine | None = None) -> FastAPI:
    if engine is None:
        config = cfg_mod.load()
        refs_dir = os.environ.get("EAR_REFS_DIR")
        references = refs_mod.load(Path(refs_dir) if refs_dir else None, config.clip.sample_rate)
        for line in references.skipped:
            log.warning("reference skipped: %s", line)
        engine = Engine(config, references)
    log.info("ear ready: %d reference clips, scorer %s", engine.reference_count, engine.scorer.name)

    app = FastAPI(title="Al-Madaniyyah ear", docs_url=None, redoc_url=None, openapi_url=None,
                  telemetry=TELEMETRY_OFF)  # type: ignore[arg-type]
    app.state.engine = engine
    app.add_middleware(PrivateRequestLog)

    @app.exception_handler(RequestValidationError)
    async def _bad_request(request: Request, exc: RequestValidationError) -> JSONResponse:
        return _error(400, "bad_request")  # FastAPI's default would echo the input

    @app.get("/healthz")
    async def healthz() -> JSONResponse:
        return JSONResponse({"status": "ok", "references": engine.reference_count})

    @app.post("/check")
    async def check(request: Request) -> JSONResponse:
        section = request.query_params.get("section", "")
        item = request.query_params.get("item", "")
        if not (SAFE_ID.match(section) and SAFE_ID.match(item) and len(section) <= 64 and len(item) <= 64):
            return _error(400, "bad_request")
        if engine.reference_count == 0:
            return _error(503, "no_references")
        key = (section, item)
        if not engine.knows(key):
            return _error(404, "unknown_item")
        content_type = request.headers.get("content-type", "").split(";")[0].strip().lower()
        if content_type not in WAV_TYPES:
            return _error(415, "unsupported_media_type")
        limit = engine.config.clip.max_bytes
        declared = request.headers.get("content-length")
        if declared is not None and (not declared.isdigit() or int(declared) > limit):
            return _error(413 if declared.isdigit() else 400, "too_large" if declared.isdigit() else "bad_request")

        buf = bytearray(limit)  # one fixed buffer: never grown, so no stray copies are left behind
        try:
            length = 0
            try:
                async with asyncio.timeout(engine.config.clip.read_seconds):
                    async for chunk in request.stream():
                        if length + len(chunk) > limit:
                            return _error(413, "too_large")
                        buf[length:length + len(chunk)] = chunk
                        length += len(chunk)
            except TimeoutError:
                return _error(408, "too_slow")
            if length == 0:
                return _error(422, "not_wav")
            verdict = await run_in_threadpool(check_buffer, engine, buf, length, key)
        except WavError as e:
            return _error(422 if e.code == "not_wav" else 415, e.code)
        except Exception as e:  # noqa: BLE001
            log.error("check failed: %s", type(e).__name__)
            return _error(500, "internal")
        finally:
            wipe(buf)
        confidence = float(np.clip(verdict.confidence, 0.0, 1.0))
        return JSONResponse({"result": verdict.result, "confidence": round(confidence, 3)},
                            headers={"Cache-Control": "no-store"})

    return app
