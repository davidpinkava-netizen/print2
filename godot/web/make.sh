#!/bin/bash
# Usage: GODOT=/path/to/godot web/make.sh
set -e
cd "$(dirname "$0")/.."
mkdir -p build/web build/page
"${GODOT:-godot}" --headless --path . --export-release Web build/web/index.html
gzip -9 -n -c build/web/index.wasm > build/page/engine.bin
cp build/web/index.pck build/page/game.bin
cp build/web/index.js build/web/index.audio.worklet.js build/web/index.audio.position.worklet.js build/page/
sed "s#/\*SIZE\*/1#$(stat -c %s build/page/engine.bin)#;s#/\*GAME\*/1#$(stat -c %s build/page/game.bin)#" web/index.html > build/page/index.html
