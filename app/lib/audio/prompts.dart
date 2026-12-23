// Every line the app speaks, by ARB key (tracker P1-08, G-07: children who
// cannot read yet hear every instruction). Each is one fixed recording per
// language in assets/audio/prompts/<language>/<key>.m4a; the list is also the
// recording script in docs/prompt-recording-script.md.

/// Lines played today.
const spokenPrompts = <String>{
  // First run and the map.
  'chooseLanguage',
  'mapLocked',
  'restBody',
  'parentGateHint',
  // In a level.
  'stepListen',
  'stepFindIt',
  'stepTraceIt',
  'feedbackRight',
  'feedbackTryAgain',
  'reviewTime',
  'levelDone',
  'stopLevelQuestion',
  ...sayItPrompts,
};

/// Lines for Say it (P1-02), recorded with the others so the voice is the same.
const sayItPrompts = <String>{'stepSayIt', 'micHint', 'feedbackCouldntHear'};
