#!/usr/bin/env bash
# Makes the app's four sound effects from plain sine notes with sox (tracker
# P1-07). They are our own, so they carry no licence. Calm by design (D-12):
# soft notes that peak well below the reciter, and "try again" is a gentle
# falling pair, never a buzzer. Run from the repo root:
#   tools/sounds/make_effects.sh
set -euo pipefail
out=app/assets/audio/effects
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$out"

# note FILE SECONDS HZ: one sine note with a quick start and a soft end.
note() { sox -n -r 44100 -c 1 -b 16 "$1" synth "$2" sine "$3" fade q 0.006 "$2" "$(echo "$2 * 0.7" | bc -l)"; }

# join OUT PEAK_DB NOTES...: the notes one after another, at the given peak.
join() { local o=$1 peak=$2; shift 2; sox "$@" "$tmp/joined.wav"; sox "$tmp/joined.wav" "$o" gain -n "$peak"; }

note "$tmp/t.wav" 0.05 1046.50
join "$out/tap.wav" -20 "$tmp/t.wav"

note "$tmp/r1.wav" 0.11 659.25
note "$tmp/r2.wav" 0.26 880.00
join "$out/right.wav" -12 "$tmp/r1.wav" "$tmp/r2.wav"

note "$tmp/a1.wav" 0.14 392.00
note "$tmp/a2.wav" 0.22 329.63
join "$out/tryAgain.wav" -16 "$tmp/a1.wav" "$tmp/a2.wav"

note "$tmp/s1.wav" 0.10 523.25
note "$tmp/s2.wav" 0.10 659.25
note "$tmp/s3.wav" 0.10 783.99
note "$tmp/s4.wav" 0.42 1046.50
join "$out/stars.wav" -12 "$tmp/s1.wav" "$tmp/s2.wav" "$tmp/s3.wav" "$tmp/s4.wav"

for f in "$out"/*.wav; do printf '%s ' "$f"; soxi -D "$f"; done
