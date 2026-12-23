#!/usr/bin/env bash
# Builds the app as a web page for showing it in a browser (an iPhone, a laptop).
# Usage: tools/web/build.sh OUT_DIR
# It works in a copy, so app/ is not touched. The page needs no other server and can sit
# in any folder. Clips become MP3 there, which every browser plays. Progress is not kept
# after the page is closed, and every lesson is open: this is for a demo, the phone app is the product.
set -euo pipefail
out=$(realpath -m "$1")
root=$(cd "$(dirname "$0")/../.." && pwd)
[ ! -e "$out" ] || { echo "$out already exists" >&2; exit 1; }
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
tar -C "$root/app" --exclude=./build --exclude=./.dart_tool --exclude=./android --exclude=./ios --exclude=./test -cf - . | tar -C "$work" -xf -
cd "$work"
find assets/audio -name '*.m4a' -print0 | xargs -0 -P 4 -I{} sh -c 'ffmpeg -nostdin -v error -i "$1" -c:a libmp3lame -q:a 3 "${1%.m4a}.mp3" && rm "$1"' _ {}
grep -rl '\.m4a' lib assets --include='*.dart' --include='*.json' | xargs sed -i 's/\.m4a/.mp3/g'
flutter build web --release --no-web-resources-cdn --pwa-strategy=none --dart-define=DEMO=true
cd build/web
# Only the two CanvasKit builds the page asks for.
rm -rf canvaskit/webparagraph canvaskit/skwasm* canvaskit/wimp* .last_build_id
find . -name '*.symbols' -delete
sed -i 's#<base href="/">#<base href="./">#' index.html
mkdir -p "$(dirname "$out")"
cp -r . "$out"
echo "$(find "$out" -type f | wc -l) files, $(du -sh "$out" | cut -f1) in $out"
