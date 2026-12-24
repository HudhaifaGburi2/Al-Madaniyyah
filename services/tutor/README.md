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

## "Ask the tutor", for grown-ups only

Hg (23 December 2026): the live AI is for ages 18 and over. Behind the parent gate, a
parent types a question about teaching the child. The model picks one entry of
`tutor/answers.py` (the author's words from pages 6 to 14, with the page) or says the
question is outside the Qaida. The service returns only that entry's id, and the app shows
the text it already holds. The ready questions on the screen work with no internet.
No child's voice, text or name goes to it.

Build the app with `--dart-define=TUTOR_URL=https://<host>`. Without it, only the
ready questions are offered. For testing only, `--dart-define=TUTOR_TEST=true` adds a field
on that screen for typing the server's address; never set it for a release. Only such a build accepts an `http://`
address, for a server with no domain yet. To see how a real model does on 38 marked questions:

```sh
OPENROUTER_API_KEY=... python -m tutor.try_model [model ...]
```

## What works today, with no key

- **The app's lines:** `python -m tutor.export` writes `lines.json`, `answers.json`
  and `names.json` in `app/assets/tutor/`. Run it after editing their sources; a test fails if you forget.
- **The family session with buttons:** `app/lib/tutor/family_session.dart`. No
  microphone, no internet.
- **The recording script:** `python -m tutor.record --out voice --dry-run` writes
  `script.tsv`: 1,168 files, about 58,000 characters. A person can read it aloud, or
  Eleven v4 can (below).

```sh
cd services/tutor
uv venv --python 3.11 .venv
uv pip install --python .venv/bin/python --require-hashes -r requirements.txt -r requirements-dev.txt
.venv/bin/python -m pytest -q
```

## Making the voice files

In a shell on the tutor's own server (Coolify: the application's Terminal), where the key
already is:

```sh
python -m tutor.record --samples                      # six voices; listen to them all at /voice/
python -m tutor.record --boy abdulrahman --girl ghaida   # every clip, then /voice/voice.zip
```

Hg (24 December 2026): a man's voice for a boy, a woman's for a girl. The app picks by
what the family said at the gate, and uses the man's when they did not say. Each voice
has a whole set, with every name in both, because some names are given to boys and girls.

A second run goes on where the first stopped, and changing one of the two voices pays only
for that one. Files are in `/tmp/voice` and are gone after the next deployment. The
`/voice/` addresses only hand over finished files, so nobody can spend credit through
them. Unzip `voice.zip` into `app/assets/audio/tutor/`, as it is.

With `ELEVENLABS_API_KEY` set, the clips come straight from ElevenLabs and use its credits;
the key needs only "Text to Speech". The voices are from its library: `sultan`, `abdulrahman` and
`saud`, men from the Gulf, and `ghaida`, `sara` and `farah`, women from the Levant (Hg's
wish; chosen from their descriptions, not by listening), or any voice ID from that library.
They read our Modern Standard Arabic lines; a listener has to check that no dialect slips in. ElevenLabs gives library
voices to paid plans only. Without that key, `OPENROUTER_API_KEY` pays, and the
voices are `george`, `sarah` and `matilda`, which ElevenLabs ends on 31 December 2026.

The clips are made once, before release, so the app holds no key and works offline. Each
of the 179 common names in `tutor/names.py` becomes a clip ("يا محمد"). The child's own
name is never sent: the app looks it up on the phone, however it is spelled, and a name
that is not on the list is shown but not spoken.

One full run is about 58,000 characters: about $4.70 at $0.08 per 1,000 characters
(OpenRouter, read 23 December 2026). It is not known how well v4 follows Arabic vowel
marks, so the teacher's check matters.

Before using ElevenLabs' voice in a children's app, ask them in writing. Their policy has
a "Protection of Minors" section whose text we could not read.

## Keys

Keys go in the host's secret store as environment variables. Never in the app, the repo
or a chat. Set a spending limit on each key at the provider.

| Variable | For |
|---|---|
| `OPENROUTER_API_KEY`, `TUTOR_MODEL` | Understanding what was said. Default model `anthropic/claude-haiku-5.5` |
| `ELEVENLABS_API_KEY` | Optional: recording the voice straight from ElevenLabs |
| `ELEVENLABS_API_KEY` with `ELEVENLABS_AGENT_ID`, `TUTOR_AGENT_SECRET`, `TUTOR_TESTER_CODE` | Live voice. Off unless all are set |
| `TUTOR_DAILY_CALLS` | Paid calls per day and per running copy (2000) |

OpenRouter is asked to use only providers that keep nothing (`zdr`) and collect nothing,
and that enforce the fixed list. OpenRouter's public list (23 December 2026) shows one such
provider for the default model, Google. If it is away, the tutor says it can't be reached.

## Running it on Coolify

Hg chose their Coolify server (23 December 2026).

1. New application from this repository, branch `main`, build pack **Dockerfile**, base
   directory `/services/tutor`, port `8080`.
2. Add a domain with `https://`. The app refuses plain `http`.
3. Environment variable `OPENROUTER_API_KEY`, with "Build time" set to not available.
4. Leave Coolify's own health check off: the Dockerfile has one, and the image has no curl.
5. Deploy, then open `https://<host>/healthz`: it should say `"model": true`.

Steps 1 to 4 follow Coolify's documentation; they have not been tried on the server yet.

## Routes

| Route | Does |
|---|---|
| `POST /v1/parent/ask` `{question}` | A grown-up's question. Returns `{answer}`: an id from `answers.py`, `outside` or `unclear`. 503 when the model can't be reached |
| `POST /v1/family/live` with `X-Tester-Code` | A link for a live session, for **adult testers only** |
| `POST /v1/agent/chat/completions` | What the ElevenLabs agent calls for each reply, in place of a model of its own |
| `GET /voice/` | A page to listen to the finished samples |
| `GET /voice/{file}` | The finished voice samples and zip, if made on this server |
| `GET /healthz` | Is it up, and what is switched on |

`form` is `m` or `f`. Nothing said is stored or logged. The app calls only
`/v1/parent/ask`. It has no sign-in: before the public release it needs a check that the caller is our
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
- a speech-to-text model on our own server would turn speech into text for a route of its own;
- consent is separate from the rest, off by default, behind the parent gate, and says
  what is sent, why, where, that nothing is kept, and how to turn it off;
- OpenRouter would then see the child's words as text (never the voice or the name), so
  the consent and the privacy policy must say that too, or the model is hosted as well.

An adult can test live voice sooner. In ElevenLabs create an agent with a custom LLM at
`https://<host>/v1/agent`, put `TUTOR_AGENT_SECRET` as its key, leave the agent's first
message empty, and choose `eleven_v4_turbo`. ElevenLabs' newer Realtime models do not
accept a custom LLM, so they cannot be held to our lines. This link has not been tried
against the real service; in particular the secret is assumed to arrive as a Bearer token.
