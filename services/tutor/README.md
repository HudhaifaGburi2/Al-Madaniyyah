# The tutor

The AI tutor of المدنية. Hg's rule: it never answers anything outside القاعدة المدنية.

## How the rule is kept

The tutor cannot make up a sentence. Every sentence is written in advance in
`tutor/lines.py`, from the book's pages 11 to 20 and Hg's own wording.

1. Someone says something. A language model may be asked what they *meant*, and must
   choose one word from a fixed list (`MEANINGS` in `tutor/understand.py`).
2. Plain rules pick the next line for that meaning (`tutor/replies.py`).
3. The line is played or shown.

So a tricked or broken model can at worst cause the wrong one of our own lines.
`tests/test_only_qaida.py` asks ten outside questions against 22 model answers,
including hostile ones, and checks that every reply is made only of our lines. These
tests use a stand-in model. **No real model has been tried yet**, so how often it picks
the right meaning is unknown.

The tutor also never says a reading was right or wrong. That needs evidence we do not
have (GATE-0). In the family session the grown-up says so.

A Qaida teacher has to approve the lines, their vowel marks and every recording (G-17).

## What works today, with no key

- **The app's lines:** `python -m tutor.export` writes `app/assets/tutor/lines.json`.
  Edit `lines.py`, then run it; a test fails if you forget.
- **The family session with buttons:** `app/lib/tutor/family_session.dart`. No
  microphone, no internet.
- **The recording script:** `python -m tutor.record --out voice --dry-run` writes
  `script.tsv`: 275 files, about 15,500 characters. A person can read it aloud, or
  Eleven v4 can (below).

```sh
cd services/tutor
uv venv --python 3.11 .venv
uv pip install --python .venv/bin/python --require-hashes -r requirements.txt -r requirements-dev.txt
.venv/bin/python -m pytest -q
```

## Making the voice files

```sh
ELEVENLABS_API_KEY=... python -m tutor.record --voice VOICE_ID --out voice --names names.txt
```

Copy the result to `app/assets/audio/tutor/`. It is made once, before release, so the app
holds no key and works offline. `names.txt` is a list of common names, one per line, and
each becomes a clip ("يا محمد"). The child's own name is never sent: the app looks for a
clip with that name, and if there is none the line plays without it.

At the list price of $0.08 per 1,000 characters (read 23 December 2026) one full run is
about $1.25, plus names. ElevenLabs' pages do not say how well v4 follows Arabic vowel
marks, so the teacher's check matters.

Before using ElevenLabs' voice in a children's app, ask them in writing. Their policy has
a "Protection of Minors" section whose text we could not read.

## Keys

Keys go in the host's secret store as environment variables. Never in the app, the repo
or a chat. Set a spending limit on each key at the provider.

| Variable | For |
|---|---|
| `OPENROUTER_API_KEY`, `TUTOR_MODEL` | Understanding what was said. Default model `anthropic/claude-haiku-5.5` |
| `ELEVENLABS_API_KEY` | Recording the lines; opening a live session |
| `ELEVENLABS_AGENT_ID`, `TUTOR_AGENT_SECRET`, `TUTOR_TESTER_CODE` | Live voice. Off unless all are set |
| `TUTOR_DAILY_CALLS` | Paid calls per day and per running copy (2000) |

OpenRouter is asked to use only providers that keep nothing (`zdr`) and collect nothing,
and that enforce the fixed list. Not yet confirmed that the default model has such a
provider: if not, calls fail and the tutor says "I didn't hear well".

## Routes

| Route | Does |
|---|---|
| `POST /v1/ask` `{letter, said, name?, form?}` | A question in a lesson, as text. Returns the lines to say |
| `POST /v1/family/live` with `X-Tester-Code` | A link for a live session, for **adult testers only** |
| `POST /v1/agent/chat/completions` | What the ElevenLabs agent calls for each reply, in place of a model of its own |
| `GET /healthz` | Is it up, and what is switched on |

`form` is `m` or `f`. Nothing said is stored or logged. The app calls none of these yet.
`/v1/ask` has no sign-in: before it goes public it needs a check that the caller is our
app (Play Integrity, App Attest) or a rate limit in front.

## Live voice (not for children yet)

ElevenLabs' privacy policy (updated 19 December 2026) says users are "strictly prohibited
from uploading, transmitting, emailing, or otherwise providing us with voice data from or
about anyone under the age of 18". We found no exception for a parent's consent. Apple's
Kids Category rule 1.3 also bars sending personal information to third parties, and Google
Play bars services not approved for child-directed use.

So Hg chose (23 December 2026): buttons now; later, the child's voice with the father's
consent, for education, checked by **a model we host ourselves**. For that step:

- the ear (`services/ear`) already checks one short clip and keeps nothing. It still
  needs reference clips and GATE-0;
- a speech-to-text model on our own server would turn speech into text for `/v1/ask`;
- consent is separate from the rest, off by default, behind the parent gate, and says
  what is sent, why, where, that nothing is kept, and how to turn it off;
- OpenRouter would then see the child's words as text (never the voice or the name), so
  the consent and the privacy policy must say that too, or the model is hosted as well.

An adult can test live voice sooner. In ElevenLabs create an agent with a custom LLM at
`https://<host>/v1/agent`, put `TUTOR_AGENT_SECRET` as its key, leave the agent's first
message empty, and choose `eleven_v4_turbo`. ElevenLabs' newer Realtime models do not
accept a custom LLM, so they cannot be held to our lines. This link has not been tried
against the real service; in particular the secret is assumed to arrive as a Bearer token.
