"""The HTTP contract the app will call. SYNTHETIC clips (see synth.py)."""

from __future__ import annotations

import numpy as np
from fastapi.testclient import TestClient

from conftest import wav
from ear import config as config_mod
from ear import refs as refs_mod
from ear.app import create_app
from ear.engine import Engine
from synth import RATE, pad, reciter, variant


def post(client, data, section="letters", item="ba", ctype="audio/wav", headers=None):
    h = {"Content-Type": ctype} if ctype else {}
    h.update(headers or {})
    return client.post(f"/check?section={section}&item={item}", content=data, headers=h)


def test_answer_is_exactly_result_and_confidence(client):
    r = post(client, wav(pad(reciter("ba", 0))))
    assert r.status_code == 200
    body = r.json()
    assert set(body) == {"result", "confidence"}
    assert body["result"] == "right"
    assert isinstance(body["confidence"], float) and 0.0 <= body["confidence"] <= 1.0
    assert r.headers["cache-control"] == "no-store"


def test_another_item_is_not_right(client):
    body = post(client, wav(variant("ta", 1)), item="ba").json()
    assert body["result"] in ("close", "couldnt_hear")


def test_silence_is_couldnt_hear_with_zero_confidence(client):
    assert post(client, wav(np.zeros(RATE, np.float32))).json() == {"result": "couldnt_hear", "confidence": 0.0}


def test_content_type_parameters_are_allowed(client):
    assert post(client, wav(pad(reciter("ba", 0))), ctype="audio/wav; codecs=1").status_code == 200
    assert post(client, wav(pad(reciter("ba", 0))), ctype="audio/x-wav").status_code == 200


def test_unknown_item_or_section(client):
    assert post(client, wav(pad(reciter("ba", 0))), item="nosuch").json() == {"error": "unknown_item"}
    assert post(client, wav(pad(reciter("ba", 0))), section="words").status_code == 404


def test_bad_parameters(client):
    for section, item in (("letters", ""), ("", "ba"), ("letters", "../ba"), ("letters", "b a"), ("letters", "x" * 65)):
        r = post(client, wav(pad(reciter("ba", 0))), section=section, item=item)
        assert (r.status_code, r.json()) == (400, {"error": "bad_request"})
    r = client.post("/check", content=b"", headers={"Content-Type": "audio/wav"})
    assert r.status_code == 400


def test_wrong_media_type(client):
    for ctype in ("application/octet-stream", "audio/mpeg", "multipart/form-data; boundary=x", None):
        assert post(client, wav(pad(reciter("ba", 0))), ctype=ctype).status_code == 415


def test_too_large_by_declared_length(client, engine):
    big = b"\x00" * (engine.config.clip.max_bytes + 1)
    r = post(client, big)
    assert (r.status_code, r.json()) == (413, {"error": "too_large"})


def test_too_large_while_streaming_without_a_length(client, engine):
    chunk = b"\x00" * 32768
    n = engine.config.clip.max_bytes // len(chunk) + 2
    r = post(client, iter([chunk] * n))
    assert (r.status_code, r.json()) == (413, {"error": "too_large"})


def test_a_three_second_clip_fits_the_limit(client):
    three = np.concatenate([pad(reciter("ba", 0)), np.zeros(3 * RATE, np.float32)])[: 3 * RATE]
    assert len(wav(three)) == 96044
    assert post(client, wav(three)).status_code == 200


def test_empty_and_non_wav_bodies(client):
    assert (post(client, b"").status_code, post(client, b"").json()) == (422, {"error": "not_wav"})
    assert post(client, b"ID3\x04 this is an mp3").json() == {"error": "not_wav"}


def test_wav_in_another_format(client):
    from ear.wav import to_wav_bytes
    r = post(client, to_wav_bytes(np.zeros(44100, np.float32), 44100))
    assert (r.status_code, r.json()) == (415, {"error": "unsupported_format"})


def test_poor_audio_is_couldnt_hear_not_an_error(client):
    too_long = pad(reciter("ba", 0), before=1.5, after=1.5)
    assert post(client, wav(too_long)).json()["result"] == "couldnt_hear"
    assert post(client, wav(reciter("ba", 0)[:1000])).json()["result"] == "couldnt_hear"


def test_no_references_loaded_is_503(tmp_path):
    empty = Engine(config_mod.load(), refs_mod.load(tmp_path, RATE))
    with TestClient(create_app(empty)) as c:
        assert c.get("/healthz").json() == {"status": "ok", "references": 0}
        r = post(c, wav(np.zeros(RATE, np.float32)))
        assert (r.status_code, r.json()) == (503, {"error": "no_references"})


def test_health_and_nothing_else_is_served(client, engine):
    assert client.get("/healthz").json() == {"status": "ok", "references": engine.reference_count}
    assert client.get("/check").status_code == 405
    for path in ("/docs", "/redoc", "/openapi.json", "/"):
        assert client.get(path).status_code == 404


def test_built_in_telemetry_is_switched_off(engine):
    app = create_app(engine)
    assert {k: app._telemetry[k] for k in ("tracing", "metrics", "logs", "operation_spans", "auto_configure")} == {
        "tracing": False, "metrics": False, "logs": False, "operation_spans": False, "auto_configure": False}


def test_a_clip_that_arrives_too_slowly_is_refused(engine, monkeypatch):
    # A slow upload would hold a connection and a buffer open: the body must
    # arrive within clip.read_seconds.
    import asyncio
    import dataclasses

    import httpx

    from ear.app import create_app
    from synth import pad, reciter

    monkeypatch.setattr(engine, "config", dataclasses.replace(
        engine.config, clip=dataclasses.replace(engine.config.clip, read_seconds=0.2)))
    body = wav(pad(reciter("ba", 0)))

    async def slowly():
        yield body[:1000]
        await asyncio.sleep(0.6)
        yield body[1000:]

    async def send() -> httpx.Response:
        async with httpx.AsyncClient(transport=httpx.ASGITransport(app=create_app(engine)), base_url="http://ear") as c:
            return await c.post("/check?section=letters&item=ba", content=slowly(), headers={"Content-Type": "audio/wav"})

    r = asyncio.run(send())
    assert r.status_code == 408 and r.json() == {"error": "too_slow"}
