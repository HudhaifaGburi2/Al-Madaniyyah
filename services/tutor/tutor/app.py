"""The tutor's HTTP service. See README.md for the routes and the app's side.

Every reply that can reach a child is built by lines.render(). Nothing said to the
service is stored or logged: one log line per request, with method, path and status.
"""

from __future__ import annotations

import hmac
import json
import logging
import time

import httpx
from starlette.applications import Starlette
from starlette.requests import Request
from starlette.responses import FileResponse, HTMLResponse, JSONResponse, Response, StreamingResponse
from starlette.routing import Route

from . import config as cfg_mod
from .curriculum import BY_ID, LETTERS
from .lines import FORMS, all_sentences, clean_name, plain, render
from .record import DOWNLOAD, OUT
from .replies import Said, in_family
from .understand import Model, ModelDown, OpenRouter, answer_for, meaning_of

log = logging.getLogger("tutor")
MAX_BODY = 64_000
NO_STORE = {"Cache-Control": "no-store"}


class Bad(Exception):
    def __init__(self, status: int, code: str) -> None:
        self.status, self.code = status, code


class Budget:
    """Calls that cost money, per day and per running copy. The hard limit is the
    credit limit set on each key at the provider."""

    def __init__(self, limit: int) -> None:
        self.limit, self.day, self.used = limit, 0, 0

    def spend(self) -> bool:
        today = int(time.time() // 86400)
        if today != self.day:
            self.day, self.used = today, 0
        self.used += 1
        return self.used <= self.limit


async def _body(request: Request) -> dict:
    raw = bytearray()
    async for chunk in request.stream():
        raw += chunk
        if len(raw) > MAX_BODY:
            raise Bad(413, "too_large")
    try:
        data = json.loads(raw)
    except ValueError:
        raise Bad(400, "bad_request") from None
    if not isinstance(data, dict):
        raise Bad(400, "bad_request")
    return data


def _who(data: dict) -> tuple[str | None, str]:
    form = data.get("form", "m")
    return clean_name(data.get("name")), form if form in FORMS else "m"


def _letters(data: dict) -> list[str]:
    raw = data.get("letters")
    known = [x for x in raw if isinstance(x, str) and x in BY_ID] if isinstance(raw, list) else []
    return list(dict.fromkeys(known))[:5] or [LETTERS[0].id]


def _same(given: str, expected: str) -> bool:
    return bool(expected) and hmac.compare_digest(given.encode(), expected.encode())


def read_back(text: str, sentences: dict[str, Said]) -> list[Said]:
    """Which lines an earlier tutor turn was made of. The live service sends back what
    was heard, so the last line may be cut short: it still counts if it can only be one."""
    rest, out = plain(text), []
    while rest:
        whole = max((s for s in sentences if rest.startswith(s)), key=len, default=None)
        if whole is None:
            cut = [v for s, v in sentences.items() if s.startswith(rest)]
            if len(cut) == 1:
                out.append(cut[0])
            break
        out.append(sentences[whole])
        rest = rest[len(whole):]
    return out


def create_app(config: cfg_mod.Config | None = None, model: Model | None = None,
               client: httpx.AsyncClient | None = None) -> Starlette:
    config = config or cfg_mod.load()
    client = client or httpx.AsyncClient()
    if model is None and config.openrouter_key:
        model = OpenRouter(config, client)
    budget = Budget(config.daily_calls)

    def paid_model() -> Model | None:
        return model if model is not None and budget.spend() else None

    async def healthz(request: Request) -> Response:
        return JSONResponse({"status": "ok", "model": model is not None, "live": config.live})

    async def ask(request: Request) -> Response:
        """A grown-up's question (Hg: the live AI is for ages 18 and over). Returns the id
        of one of the book's texts; the app holds the texts and shows no others."""
        question = (await _body(request)).get("question")
        if not isinstance(question, str):
            raise Bad(400, "bad_request")
        try:
            answer = await answer_for(question, paid_model())
        except ModelDown:
            raise Bad(503, "tutor_away") from None
        return JSONResponse({"answer": answer}, headers=NO_STORE)

    async def voice(request: Request) -> Response:
        """The clips tutor.record made on this server, to put in the app. Making them
        takes a shell on the server; this only hands over the finished files."""
        name = request.path_params["name"]
        if not DOWNLOAD.fullmatch(name) or not (OUT / name).is_file():
            raise Bad(404, "not_found")
        return FileResponse(OUT / name, media_type="application/zip" if name.endswith(".zip") else "audio/mpeg", headers=NO_STORE)

    async def voices(request: Request) -> Response:
        """The finished samples on one page, to listen to on a phone."""
        names = sorted(p.name for p in OUT.glob("*") if DOWNLOAD.fullmatch(p.name))
        rows = "".join(f'<p>{n[7:-4]}<br><audio controls preload="none" src="/voice/{n}"></audio></p>'
                       for n in names if n.startswith("sample-"))
        if "voice.zip" in names:
            rows += '<p><a href="/voice/voice.zip">voice.zip</a></p>'
        return HTMLResponse('<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width">'
                            f'<title>Voices</title>{rows or "<p>No samples yet.</p>"}', headers=NO_STORE)

    async def live(request: Request) -> Response:
        """Opens a live family session, for adult testers only (README, "Live voice")."""
        if not config.live:
            raise Bad(503, "live_off")
        if not _same(request.headers.get("x-tester-code", ""), config.tester_code):
            raise Bad(403, "forbidden")
        if not budget.spend():
            raise Bad(429, "daily_limit")
        r = await client.get("https://api.elevenlabs.io/v1/convai/conversation/get-signed-url",
                             params={"agent_id": config.agent_id},
                             headers={"xi-api-key": config.elevenlabs_key}, timeout=10)
        if r.status_code != 200:
            raise Bad(502, "voice_service")
        return JSONResponse({"signed_url": r.json()["signed_url"]}, headers=NO_STORE)

    async def agent(request: Request) -> Response:
        """The "custom LLM" the ElevenLabs agent calls for every reply, in the OpenAI
        chat format. The agent has no other model, so it can only say our lines."""
        auth = request.headers.get("authorization", "")
        if not _same(auth.removeprefix("Bearer "), config.agent_secret):
            raise Bad(403, "forbidden")
        data = await _body(request)
        extra = data.get("elevenlabs_extra_body")
        extra = extra if isinstance(extra, dict) else {}
        name, form = _who(extra)
        messages = data.get("messages")
        turns = [m for m in messages if isinstance(m, dict) and isinstance(m.get("content"), str)] \
            if isinstance(messages, list) else []
        sentences = all_sentences(name, form)
        history = [h for m in turns if m.get("role") == "assistant" and (h := read_back(m["content"], sentences))]
        said = turns[-1]["content"] if turns and turns[-1].get("role") == "user" else ""
        question = render(*history[-1][-1], name, form) if history else ""
        meaning = await meaning_of(said, question, paid_model(), name) if history else ""
        reply = " ".join(render(line, x, name, form) for line, x in in_family(history, meaning, _letters(extra)))

        def chunk(delta: dict, finish: str | None) -> str:
            return "data: " + json.dumps({
                "id": "tutor", "object": "chat.completion.chunk", "created": 0, "model": "tutor",
                "choices": [{"index": 0, "delta": delta, "finish_reason": finish}]}, ensure_ascii=False) + "\n\n"

        async def stream():  # type: ignore[no-untyped-def]
            yield chunk({"role": "assistant", "content": reply}, None)
            yield chunk({}, "stop")
            yield "data: [DONE]\n\n"

        return StreamingResponse(stream(), media_type="text/event-stream", headers=NO_STORE)

    def safely(handler):  # type: ignore[no-untyped-def]
        async def run(request: Request) -> Response:
            try:
                response = await handler(request)
            except Bad as e:
                response = JSONResponse({"error": e.code}, status_code=e.status, headers=NO_STORE)
            except Exception as e:  # noqa: BLE001 - no traceback: it could quote what was said
                log.error("request failed: %s", type(e).__name__)
                response = JSONResponse({"error": "internal"}, status_code=500, headers=NO_STORE)
            log.info("%s %s %s", request.method, request.url.path, response.status_code)
            return response
        return run

    return Starlette(routes=[
        Route("/healthz", safely(healthz)),
        Route("/v1/parent/ask", safely(ask), methods=["POST"]),
        Route("/voice/", safely(voices)),
        Route("/voice/{name}", safely(voice)),
        Route("/v1/family/live", safely(live), methods=["POST"]),
        Route("/v1/agent/chat/completions", safely(agent), methods=["POST"]),
    ])
