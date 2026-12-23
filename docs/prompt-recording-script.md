# Spoken prompts: recording script

Every line the app speaks to a child, in Arabic and English (tracker P1-08). Children aged 5 to 10 who cannot read yet hear each instruction; the reciters are never replaced by these recordings (C-13).

**How to record**

- One warm, calm adult voice per language; the same voice for every line.
- Speak slowly and clearly, as to a 6-year-old. No music, no sound effects.
- One file per line, named by its key, for example `stepListen.m4a`.
- Mono, 44.1 or 48 kHz, AAC in .m4a (the same as the reciters' clips). Trim silence to about 0.1 s at each end; peak about -3 dBFS.
- Put the files in `app/assets/audio/prompts/ar/` and `app/assets/audio/prompts/en/`. The app plays a file when it is there and stays silent when it is not.

The text below comes from `app/lib/l10n/app_ar.arb` and `app_en.arb`. If the text changes, the line is recorded again. `app/test/spoken_prompts_test.dart` checks this script lists every line with its current text.

## First run and the map

| Key | Arabic | English |
|---|---|---|
| `chooseLanguage` | اختر اللغة | Choose a language |
| `mapLocked` | أنهِ المستوى المضيء أولًا | Finish the glowing one first |
| `restBody` | عُد غدًا لتنمو نخلتك. | Come back tomorrow to grow your palm. |
| `parentGateHint` | للكبار: اضغط مطوّلًا ثلاث ثوانٍ | Grown-ups: press and hold for 3 seconds |

## In a level

| Key | Arabic | English |
|---|---|---|
| `stepListen` | استمع | Listen |
| `stepFindIt` | اعثر عليه | Find it |
| `stepTraceIt` | ارسمه | Trace it |
| `feedbackRight` | أحسنت! | That's right! |
| `feedbackTryAgain` | قريب! استمع مرة أخرى وحاول من جديد. | Close! Listen again and try once more. |
| `reviewTime` | لنراجع معًا | Let's look again |
| `levelDone` | أنهيت المستوى! | You did it! |
| `stopLevelQuestion` | هل تريد إيقاف هذا المستوى؟ | Stop this level? |

## Say it (recorded now, used when the speaking check ships)

| Key | Arabic | English |
|---|---|---|
| `stepSayIt` | قُله | Say it |
| `micHint` | اضغط وقُله | Press and say it |
| `feedbackCouldntHear` | لم أسمعك. قرّب الهاتف قليلًا. | I couldn't hear you. Hold the phone closer. |
