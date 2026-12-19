# The ear

The ear is a small web service. A child says one Qaida item, the app sends that short
clip, and the ear answers **right**, **close** or **couldn't hear**. It belongs to
tracker task P0-17 and is the tooling for GATE-0 (G-09). Version 1's Say it step
(P1-02) uses it only if GATE-0 passes; until then levels are Listen, Find it and
Trace it (C-12).

What it is today:

- An HTTP API that keeps no audio (G-10), with tests that prove it.
- An honest mapping from scores to results (G-08): only a confident match is ever
  "right".
- A baseline scorer that needs no training (MFCC + DTW against the reciters' clips).
  Its thresholds are placeholders.
- A GATE-0 harness that compares the ear with a teacher.

**Nothing here has heard a real reciter or a real child yet.** All of its tests use
synthetic signals (formant-glide buzzes, tones and noise, labelled as such in
`tests/synth.py`). These prove the plumbing, the privacy and the decision rules. They
say nothing about accuracy on children. Only the GATE-0 recordings can show that (see
[Inputs still needed](#inputs-still-needed)).

## Running it locally

Python 3.11, with [uv](https://docs.astral.sh/uv/) or plain pip:

```sh
cd services/ear
uv venv --python 3.11 .venv
uv pip install --python .venv/bin/python --require-hashes -r requirements.txt -r requirements-dev.txt
# or: python3.11 -m venv .venv && .venv/bin/pip install --require-hashes -r requirements.txt -r requirements-dev.txt
.venv/bin/python -m pytest -q                 # 129 tests, about a minute
EAR_REFS_DIR=refs .venv/bin/python -m ear     # serves on http://0.0.0.0:8080
```

| Variable | Default | Meaning |
|---|---|---|
| `EAR_REFS_DIR` | none (then every check gets 503) | Reference clips: `<dir>/<section>/<item>/<reciter>.wav`, and the item's text in `<dir>/<section>/<item>/text.txt` (items with the same text are not compared as rivals) |
| `EAR_CONFIG` | `ear/default.toml` | A TOML file whose values override the defaults |
| `PORT` | `8080` | Port to listen on (Cloud Run sets it) |
| `HOST` | `0.0.0.0` | Address to bind |

### Reference clips

The reciters' clips come from `tools/audio`. Its `--ear-refs DIR` option writes a
16 kHz mono 16-bit WAV of every matched clip to `DIR/<section>/<item>/<reciter>.wav`.
That is exactly the layout this service loads at start-up:

```sh
cd tools/audio
.venv/bin/python -m audiomatch ../../app/assets/content/<section>.json \
  --reciter reciter-1=/path/to/reciter-1 --reciter reciter-2=/path/to/reciter-2 \
  --app-dir ../../app --ear-refs ../../services/ear/refs
```

`refs/` is git-ignored. Load the clips into the container at deploy time by mounting
them or by building a derived image; they are not part of this image. The ear
compares a clip with every reciter it has for the item, so two or three reciters per
item is better than one. Items that have only one reciter cannot be checked by
`eval.gate0 reciters` (see below).

### Container

```sh
docker build -t madaniyyah-ear services/ear
docker run --read-only -p 8080:8080 -v "$PWD/services/ear/refs:/refs:ro" madaniyyah-ear
```

The image is based on `python:3.11-slim-bookworm`, pinned by digest. Dependencies are
installed with `--require-hashes`. It runs as uid 10001, not root, holds only `ear/`,
and is about 218 MB. It needs no writable filesystem: it was smoke-tested with
`--read-only --cap-drop ALL`. It is built for Cloud Run (it listens on `$PORT`) but
has not been deployed.

## The API

### `POST /check?section=<section id>&item=<item id>`

The body is the clip itself, not a multipart form. Use `Content-Type: audio/wav`
(`audio/x-wav`, `audio/wave` and `audio/vnd.wave` are also accepted).

| Requirement | Value |
|---|---|
| Format | RIFF WAV, 16-bit PCM, **mono, 16,000 Hz** (WAVE_FORMAT_EXTENSIBLE is fine) |
| Length | 0.25 s to about 3 s of audio (`[clip]` in the config) |
| Size | at most 131,072 bytes (a 3 s clip is 96,044 bytes) |

The ids are the content file's section and item ids (`[A-Za-z0-9][A-Za-z0-9._-]*`,
at most 64 characters). The request carries **no child identifier** and must never
carry one: the query string appears in the host's request logs (see below).

A successful check returns:

```json
{"result": "right", "confidence": 0.84}
```

`result` is `right`, `close` or `couldnt_hear`. `confidence` runs from 0 to 1 and is
rounded to 3 decimals. The body never contains anything else, and these keys are
asserted exactly in the tests.

| Status | Body `error` | When |
|---|---|---|
| 200 | none | The check ran. Poor audio is a 200 with `couldnt_hear`, not an error |
| 400 | `bad_request` | The section or item id is missing or malformed |
| 404 | `unknown_item` | No reference clips for this section and item |
| 408 | `too_slow` | The body did not arrive within `clip.read_seconds` (30 s). A slow upload cannot hold a connection open |
| 413 | `too_large` | The body is over the limit, whether declared or streamed. Refused before parsing |
| 415 | `unsupported_media_type` | The Content-Type is not WAV |
| 415 | `unsupported_format` | The clip is WAV but not 16 kHz mono 16-bit PCM |
| 422 | `not_wav` | The body is empty, not a WAV, or truncated |
| 500 | `internal` | Anything else. Only the exception's type name is logged |
| 503 | `no_references` | The service started without reference clips |

Every response has `Cache-Control: no-store`. No error response ever echoes the
input. FastAPI's default validation error would echo it, so it is replaced.

### `GET /healthz`

Returns `{"status": "ok", "references": <number of reference clips>}`. Treat 0 as
not ready.

### Suggested feedback in the app (the lead developer decides)

| Ear | Child sees and hears (G-08) |
|---|---|
| `right` | Praise |
| `close` | "Almost: listen and try again", then the reciter plays |
| `couldnt_hear` | "I couldn't hear that: try again closer", never a judgement |
| no answer (offline, timeout, any error status) | The offline state, never a guess |

**For the lead developer:** the ear has no "wrong". A clip that confidently sounds
like a *different* item also comes back as `close`, because G-08 says never say
"wrong". So `close` covers both "nearly" and "that was another letter", and the
child-facing wording has to suit both. "Almost: listen and try again" does.

### HTTPS

The service speaks plain HTTP on `$PORT`. **HTTPS is terminated by the host**: Cloud
Run, or a load balancer in front of the container. G-10 ("sent over HTTPS") is
therefore a deployment and app setting, not something this code can enforce:

- The app must call the `https://` URL only. Even where the host redirects `http://`
  to `https://`, a POST's body has already been sent in clear before the redirect
  comes back. Android (cleartext is off by default since API 28) and iOS (App
  Transport Security) block plain HTTP unless an exception is added. Do not add one.
- Do not expose the container port directly to the internet without TLS in front.
- `proxy_headers` is off and the client's address is never used or logged.

## Who may call it, and how often

Nothing in the code checks who is calling: the service must not be reachable by
anyone with its address. Decide this with the backend (IN-12), before it is deployed:

- **Callers.** Deploy with `--no-allow-unauthenticated`, so only the app's backend
  (or an API gateway in front) can call it, and that gateway checks that requests come
  from the real app (App Check on Android and iOS, or a token from the parent's
  account). The app never holds a key for this service.
- **Cost of one check.** A check compares the clip with every item of its section, so
  it is CPU-bound and grows with the section's size and the clips' length. Measured on
  2026-12-19 on an i7-8750H laptop, one core, with the synthetic references: about 0.01 s
  of CPU for a 3 s clip in the 7-item test section, 0.1 s in a 308-item section (the
  same references copied). Real recordings are longer than the synthetic ones: measure
  again on them. Set Cloud Run's `--concurrency` to the instance's CPUs,
  `--max-instances` to cap the bill, and `--timeout` to a few seconds. A per-install rate limit belongs at the gateway; a child taps the mic a few
  times a minute, not more.
- **Slow uploads** get 408 after `clip.read_seconds`, and a body over the limit gets 413
  before parsing, so one connection holds at most one 128 KB buffer for 30 s.

## Privacy: what is guaranteed and how it is tested (G-10)

The clip is checked in memory only, never written anywhere, and wiped as soon as the
check ends.

| Guarantee | How the code does it | Test that proves it |
|---|---|---|
| The clip never touches disk | The raw body is read with `request.stream()` into one fixed `bytearray`, never via `UploadFile` (which spools to a temporary file). It is parsed by `ear/wav.py` from memory; no ffmpeg, no subprocess | An audit hook (`sys.addaudithook`) records every write-mode `open`, `os.remove/rename/mkdir`, `tempfile.mkstemp/mkdtemp`, `subprocess.Popen`, `os.system/exec/fork` and outbound `socket.connect/sendto` during requests; none may occur. `open`, `io.open`, `os.open`, `tempfile.*` and `pathlib` writes are patched and must never be called. `TMPDIR` and the working folder start empty and must stay empty (`tests/test_privacy.py`) |
| The clip never reaches a log | uvicorn's access log is off (it would log the URL and the client's address). One line per request is logged by `PrivateRequestLog`: method, path, status, milliseconds. A catch-all logs only an exception's **type name**; tracebacks and messages are dropped by a filter on every log handler | Every test clip carries a marker byte pattern. All log records at DEBUG, stdout and stderr are searched for it as raw bytes, repr, hex and base64. This covers a good clip, malformed, truncated, wrong-format, oversized (declared and streamed), too slow (408), unknown-item and wrong-type requests, a scorer and a parser that put the clip into their exception message, and an exception escaping an endpoint |
| Responses never echo it | Fixed JSON bodies only | The same search runs over every response |
| It is wiped after the check | `check_buffer` zeroes the samples and the buffer in `finally`, on success and on failure. The endpoint zeroes the buffer again in its own `finally` | A spy scorer confirms that the buffer and the sample array are all zeros after the check, including when parsing fails. A weak reference shows no reference to the samples survives the request |
| The same holds in the real server | `python -m ear` with its own logging config | `tests/test_server.py` starts the real server in a separate process with an audit hook, sends good, bad, oversized and non-HTTP traffic over a socket, then stops it. Its whole output must contain no marker and no audit violation, and its `TMPDIR` and working folder must still be empty |
| Every test can fail | | Each leak was put in on purpose and caught: logging the body, spilling it to a temporary file, skipping the wipe, logging an exception's message |

The container smoke test (read-only filesystem, all capabilities dropped) also ran
clean. There was no marker in `docker logs`, and writing to `/tmp` or `/srv` failed.

**Honest limits:**

- **Freed is not overwritten.** The web server receives the body as immutable `bytes`
  chunks, and the feature code makes filtered copies and spectra of the audio. These
  are released when the request ends, but Python cannot overwrite them. Their memory
  is reused rather than cleared. Only our own buffer and sample array are zeroed.
  Nothing keeps a reference to any of them.
- **The host's own logs.** Cloud Run's request log records the URL (so the section and
  item ids), the status, latency, user agent and client IP for every request. It
  never records bodies. This is outside the code and is why no child identifier may
  go in the URL. Set its retention in the Google Cloud project.
- **Swap and crash dumps** are matters for the host. Cloud Run's container filesystem
  is in memory, and the service writes nothing to it anyway.
- **Dependencies.** FastAPI 0.168 has built-in OpenTelemetry. It is switched off
  explicitly (`TELEMETRY_OFF` in `ear/app.py`), and the audit hook confirms no
  outbound connection during a request. Re-check this when upgrading FastAPI.
- **No donations (D-16).** The app never keeps a child's clip, and nothing in this
  service can keep one. Clips for tuning the ear are gathered outside the app, with
  written consent (GATE-0, Q-15).

## How a clip is judged

1. **Quality** (`ear/quality.py`). The clip is too short or too long, too quiet,
   clipped, mostly silence, or noisy (loud parts too close to the quiet parts). Any of
   these means **couldn't hear**, whatever the scorer would have said.
2. **Score** (`ear/scorer.py`). A scorer returns a score and a confidence, both from 0
   to 1. It is an interface (`Scorer`), so a pretrained model can replace the baseline
   without touching the rest; see [candidate-models.md](candidate-models.md).
3. **Verdict** (`ear/verdict.py`, a pure function, every branch unit-tested). The rules
   are applied in order; the first that matches gives the result:

   | Rule | Result |
   |---|---|
   | The audio is poor, there is no score, or a number is outside 0 to 1, NaN or the wrong type | couldn't hear, confidence 0 |
   | score ≥ `right_score` and confidence ≥ `min_confidence_right` | right |
   | `floor_score` ≤ score < `right_score` and confidence ≥ `min_confidence` | close |
   | anything else, including a high score with low confidence | couldn't hear |

   "Right" is the only result that needs positive evidence. Uncertainty can never
   become "right" (G-08).

### The baseline scorer: `mfcc_dtw`

The clip is trimmed of silence and turned into MFCCs (12 coefficients, liftered, in
plain numpy). It is then compared by dynamic time warping with every reciter's clip of
the item, and with the clips of the most similar other items in the same section (its
"cohort").

- The score is high when the clip is near the item's clips and nearer to them than to
  any other item.
- The confidence is high when that margin is large and the clip is near *something*.
  A clip unlike everything gets low confidence, so it becomes "couldn't hear" rather
  than "close".

**Every threshold in `ear/default.toml` is a placeholder.** The values were chosen so
that the synthetic tests behave. On those synthetic signals, a "child-like" variant
of the right item gave right 20 times and couldn't hear 8 times out of 28. Other
items gave close 160 times, couldn't hear 8 times and **right 0 times** out of 168.
These are not accuracy figures for the ear. Known weaknesses to test at GATE-0:

- **Children are not adults.** A child's higher pitch and shorter vocal tract move
  MFCCs away from an adult reciter's. Expect many "couldn't hear" answers until the
  thresholds are set on children. Vocal-tract-length normalisation, or features from
  a self-supervised model, are the usual remedies.
- **Steady vowels.** `cmn_coeffs = 12` removes each clip's average spectrum, which
  copes with different microphones and voices. It also removes most of what tells two
  steady sounds apart (alif and jim were the confusable pair on synthetic data). Such
  items then get couldn't hear, never a wrong right. `cmn_coeffs = 2` keeps the
  vowel's colour but makes the ear more sensitive to voice and microphone. Try both
  at GATE-0.
- **One margin for all items.** Letters that differ only in emphasis (for example س
  and ص) may need a per-item rule, or a model that hears sounds rather than
  likeness.

## GATE-0

GATE-0 passes when the ear agrees with a teacher **at least about 90% of the time on
children's recordings** (G-09). If it fails, version 1 ships listen-and-tap, and
Say it stays "record and compare with the reciter".

### 1. Score the reciters (closes P0-17's "score written down")

```sh
.venv/bin/python -m eval.gate0 reciters --refs refs --json reports/reciters.json
```

Each reciter's clip of each item is checked against the *other* reciters only, so the
clip's own copy cannot help. It is checked against its own item (it should be
**right**) and against every other item of the section (it should **never** be
right). The report gives the counts per reciter, every "other item called right" by
name, and the spread of DTW distances. The distance spread helps place
`good_distance` and `bad_distance` for adult voices.

### 2. Record and label the children (P0-18, P0-19)

- **Record with the app's own recorder**: the same phone microphones, settings and
  16 kHz mono WAV as Say it will use. A clip recorded some other way measures
  something else.
- Ask each child to read every test item **twice**, or at least a good share of the
  items. The second attempt is the only way to measure F-1's "keeps rejecting a
  correct one". This doubles IN-05's "50 items each", so agree it with Hg. Without
  repeats, the report and its result line say `NOT MEASURED`. A PASS can then still be
  printed, because G-09 itself asks only for agreement, but it has not checked that
  half of F-1.
- The teacher (IN-04) labels every clip **without seeing the ear's answer**:
  `right`, `close` (nearly), `wrong` (another sound) or `couldnt_hear`.
- Fill in `eval/labels-template.csv`: one row per clip with `clip, section, item,
  child, teacher`. `clip` is a path relative to the CSV, and `child` is a code such as
  `c07`, **never a name**. Keep the clips and the CSV out of git (`data/` is ignored)
  and handle them as the consent form says.
- Natural readings may give few `wrong` clips. The gate needs at least 20
  (`--min-wrong`) to measure "wrong called right". If there are fewer, a fair way to
  add some is to list a correct clip of item A a second time as an attempt at a
  similar item B, with the teacher label `wrong`. Say in the write-up that you did.

### 3. Tune on one half, report on the other

Choosing thresholds on the same clips you report on overstates agreement. Split the
children (for example c01 to c10 and c11 to c20). Tune `EAR_CONFIG` on the first half
only, then report the gate on the second half with the settings frozen:

```sh
.venv/bin/python -m eval.gate0 children --labels data/labels.csv --refs refs \
  --children c01,c02,c03,c04,c05,c06,c07,c08,c09,c10 --config tuned.toml   # tune
.venv/bin/python -m eval.gate0 children --labels data/labels.csv --refs refs \
  --children c11,c12,c13,c14,c15,c16,c17,c18,c19,c20 --config tuned.toml \
  --json reports/gate0.json                                                # report
```

Every clip goes through exactly the service's check: quality, then scorer, then
verdict. The report shows:

- **Agreement.** The share of clips where the ear gave the answer it should. The
  teacher has four labels and the ear three, so the mapping is printed every time:
  right to right, close to close, **wrong to close** and couldn't hear to couldn't
  hear. An ear answer of "couldn't hear" counts *against* agreement unless the teacher
  also couldn't hear, so an ear cannot pass by abstaining.
- **Right vs not right.** Agreement on accept or reject, over the clips both judged.
  Also the **abstention rate**: how often the ear could not hear a clip the teacher
  could.
- **The confusion matrix.** Teacher rows by ear columns.
- **The F-1 dangers.** Wrong called right (count and rate), close and couldn't-hear
  called right, right not accepted, and **each child and item whose correct reading
  was rejected twice or more**. Children with 3 or more correct readings rejected are
  flagged too, because a particular voice may be the problem.
- **Agreement per item**, and danger counts per item.

It ends with one line, for example:

```
GATE-0: FAIL  agreement 80.3% (need 90.0%); wrong called right 0/21 = 0.0% (max 1.0%); close or unheard called right 0.0% (max 1.0%); right repeatedly rejected 6 (max 0); 66 clips
  because: agreement 80.3% < 90.0%; 6 child-item pair(s) with a correct reading rejected twice or more (limit 0)
```

The exit code is 0 for PASS, 1 for FAIL and 2 for bad input. The default bar is:

- agreement ≥ 90%;
- wrong called right ≤ 1% of the teacher's wrong clips (with at least 20 such clips);
- close or unheard called right ≤ 1% of the clips the teacher marked close or could not
  hear (Q-12 as recommended, C-42). Accepting a reading the teacher did not accept is
  G-08's case. It is a limit of its own, so many well-handled close clips cannot hide a
  wrong reading called right;
- no child and item with a correct reading rejected twice (when measurable);
- at least 500 clips, which is half of IN-05's 20 children × 50 items;
- every labelled clip checked. A clip that cannot be read (missing, not a 16 kHz mono
  WAV, or an item with no reference clips) is listed and fails the gate, so that it is
  never quietly left out. Fix it, or take its row out of the labels file on purpose.

Each limit is a command-line option. Change one only on purpose, and write down why.
The "about 90%" in G-09 is the tracker's; the other limits are this harness's reading
of F-1, built as Q-12 recommends. Confirm them with Hg.

The tests (`tests/test_eval.py`) check the harness's arithmetic on hand-made rows,
including that an ear which always abstains fails. They also run it end to end on a
synthetic labels CSV and synthetic clips, giving both a PASS and a FAIL. The example
output above comes from that synthetic data; it is not a result.

## Inputs still needed

| Input | From | What it unblocks |
|---|---|---|
| **IN-02** The reciters' recordings of the single-letters section | Hg | Real reference clips via `tools/audio --ear-refs`; step 1 above; P0-17 done |
| **IN-05** About 20 children, with parent consent, recording 50 items each (twice each, if possible) with the app's recorder | Hg (P0-18) | Step 2 |
| **IN-04** A qualified Qaida teacher to label the children's clips blind | Hg | Steps 2 and 3; the GATE-0 figure (P0-19) |
| A decision on the GATE-0 limits other than about 90% agreement | Hg | The PASS/FAIL line |
| A Google Cloud project, if the ear passes | Hg | Deployment (not done here) |

## Files

```
ear/app.py          HTTP API, request log, the in-memory check
ear/__main__.py     python -m ear (uvicorn options: no access log)
ear/logsetup.py     log config and the filter that drops tracebacks
ear/wav.py          WAV parsing in memory
ear/quality.py      too short / long / quiet / clipped / silent / noisy
ear/features.py     trimming, MFCC and DTW in plain numpy
ear/scorer.py       the Scorer interface and mfcc_dtw
ear/verdict.py      (score, confidence, quality) -> right / close / couldnt_hear
ear/engine.py       quality + scorer + verdict, shared by the API and the harness
ear/refs.py         loads the reciters' clips at start-up
ear/config.py       settings (ear/default.toml; EAR_CONFIG overrides)
eval/gate0.py       the GATE-0 harness
candidate-models.md pretrained models to try, with licences and sizes
```

Dependencies are pinned with hashes: `requirements.txt` for the service and
`requirements-dev.txt` for the tests, compiled from the `.in` files with
`uv pip compile --generate-hashes`. Every runtime dependency has a permissive
licence: MIT, BSD-3-Clause, Apache-2.0 or PSF-2.0. numpy's licence expression also
covers bundled parts under 0BSD, Zlib and CC0-1.0. The only test-only dependency
outside these is certifi, which is MPL-2.0.
