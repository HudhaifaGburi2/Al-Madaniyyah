# Candidate models to try at GATE-0

The service ships one scorer, `mfcc_dtw`: MFCC features compared with the reciters'
clips by dynamic time warping. It needs no training and no download. It is a
baseline, and on our synthetic test signals it already shows the two weaknesses
expected on real children: a child's higher pitch and shorter vocal tract move the
features away from an adult reciter's, and per-clip normalisation blurs steady
vowels. The models below are what to compare it with at GATE-0. Any of them plugs in
behind the `Scorer` interface (`ear/scorer.py`): it must return a score and a
confidence in [0, 1] for (clip, item), and the verdict rules stay the same.

**Nothing here was downloaded or run.** Licences are the licence tags on each model's
Hugging Face card, and sizes are the weight files reported by the Hugging Face API,
both read on 2026-12-19. Re-check both before use. The licence is the model's; the
code that runs it has its own.

## Three ways to use them

1. **Better features, same matching.** Replace MFCC with a self-supervised model's
   hidden states and keep the DTW comparison with the reciters. No labels are needed,
   and these features are known to be less tied to one speaker than MFCC.
2. **Score the expected sounds.** A CTC model that outputs phonemes or Arabic letters
   gives, for each moment, how likely each sound is. Force-aligning the item's
   expected sounds and averaging their likelihood gives a goodness-of-pronunciation
   score, with no reciter clip needed at run time.
3. **Score the expected text with an ASR model.** Ask how likely the item's text is as
   the transcript, rather than transcribing freely. Free transcription of a
   one-second single letter tends to invent words.

All of these were trained mostly on adult speech. Children's voices (R-01) are the
open question, and only the GATE-0 recordings (IN-05) can answer it.

## Models

| Model | Use | Licence (card tag) | Weights |
|---|---|---|---|
| `facebook/hubert-base-ls960` | 1: features | Apache-2.0 | 377.6 MB |
| `microsoft/wavlm-base-plus` | 1: features | **unclear**: no tag; the card points to microsoft/UniSpeech's LICENSE, which is CC BY-SA 3.0 (share-alike) | 377.6 MB |
| `facebook/w2v-bert-2.0` | 1: features, multilingual pre-training | MIT | 2322.1 MB (multi-GB) |
| `facebook/wav2vec2-xlsr-53-espeak-cv-ft` | 2: multilingual phoneme recognition | Apache-2.0 | 1263.5 MB |
| `facebook/wav2vec2-lv-60-espeak-cv-ft` | 2: phoneme recognition, English-only pre-training | Apache-2.0 | 1263.5 MB |
| `jonatasgrosman/wav2vec2-large-xlsr-53-arabic` | 2: Arabic letters (CTC) | Apache-2.0 | 1262.1 MB |
| `elgeish/wav2vec2-large-xlsr-53-arabic` | 2: Arabic letters (CTC) | Apache-2.0 | 1262.2 MB |
| `tarteel-ai/whisper-tiny-ar-quran` | 3: Whisper fine-tuned on Quran recitation | Apache-2.0 | 151.1 MB |
| `tarteel-ai/whisper-base-ar-quran` | 3: same, larger | Apache-2.0 | 290.5 MB |
| `openai/whisper-tiny` / `-base` / `-small` | 3: general ASR, Arabic included | Apache-2.0 | 151.1 / 290.4 / 967.0 MB |
| `nvidia/stt_ar_fastconformer_hybrid_large_pcd_v1.0` | 2 or 3: Arabic ASR (needs NVIDIA NeMo) | CC-BY-4.0 | 459.2 MB |
| `facebook/mms-300m` | 1: features, 1,400 languages | **CC-BY-NC-4.0** (non-commercial) | 1269.7 MB |
| `facebook/mms-1b-all` | 3: ASR, 1,000+ languages | **CC-BY-NC-4.0** (non-commercial) | 3859.5 MB (multi-GB) |
| `allosaurus` (pip package) | 2: universal phone recogniser | **GPL-3.0** (GitHub repository licence) | not checked |

### Licence flags

- **MMS** (`facebook/mms-*`) is non-commercial. The app is free (GOAL-1), but "free"
  is not automatically "non-commercial" in the licence's terms. It needs a legal read
  before use.
- **allosaurus** is GPL-3.0. Linking it into the service would put the service's code
  under the GPL. Avoid it unless that is accepted.
- **WavLM**'s licence is unclear from its card. The linked text is CC BY-SA 3.0, a
  share-alike licence that is unusual for model weights. Ask before relying on it.
- The rest are Apache-2.0, MIT or CC-BY-4.0: permissive, with attribution.

## Suggested order at GATE-0

1. Run `python -m eval.gate0 reciters` and `children` with `mfcc_dtw`, both with
   `cmn_coeffs = 12` and with `cmn_coeffs = 2`, to get the baseline figure.
2. Try way 1 with `hubert-base-ls960` (small, Apache-2.0). It is the least code: the
   same DTW against the reciters, with different features.
3. Try way 2 with `wav2vec2-xlsr-53-espeak-cv-ft` or an Arabic CTC model. This is
   closest to judging the sound itself rather than its likeness to one reciter.
4. Try way 3 with `tarteel-ai/whisper-base-ar-quran` if 2 and 3 fall short.

Also measure the time per check on Cloud Run's CPU. A model of about 300M parameters
needs more memory and start-up time than the current 218 MB image. Weigh this
against "running the ear on the phone", which is out of scope for version 1
(not_in_version_1, P3-04).
