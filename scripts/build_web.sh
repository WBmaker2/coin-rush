#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
GODOT="${GODOT_BIN:-/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot}"
PROJECT="$ROOT/build/web-project"
OUT="$ROOT/build/web"

echo "== Coin Rush web build =="
rm -rf "$PROJECT" "$OUT"
mkdir -p "$PROJECT" "$OUT"

# Copy only the files needed by the game. Development addons and unused
# starter-kit asset packs are intentionally left out of the production build.
rsync -a \
  --exclude '.godot' \
  --exclude '.git' \
  --exclude 'build' \
  --exclude 'addons' \
  --exclude 'spritesheets' \
  --exclude 'spriteframes' \
  --exclude "Admurin's Freebies" \
  --exclude 'Buildings' \
  --exclude 'Characters' \
  --exclude 'Documentation' \
  --exclude 'GUI' \
  --exclude 'Icons' \
  --exclude 'Props' \
  --exclude 'Tilemaps' \
  --exclude 'Tilesets' \
  --exclude 'tiles' \
  --exclude 'screenshots' \
  --exclude 'vector' \
  --exclude 'tilemap' \
  --exclude 'scenes/Super_Retro_World_Sample_Scene.tscn' \
  --exclude 'docs' \
  --exclude 'tools' \
  --exclude '.github' \
  --exclude 'fonts/NotoSansKR.ttf*' \
  --exclude 'README.md' \
  --exclude 'LICENSE*' \
  "$ROOT/" "$PROJECT/"

# The Godot AI game helper is an editor-development autoload. A production
# build must not reference the excluded addon, so remove it from the copy.
python3 - "$PROJECT/project.godot" <<'PY'
import sys
from pathlib import Path
p = Path(sys.argv[1])
lines = p.read_text().splitlines()
lines = [line for line in lines if not line.startswith('_mcp_game_helper=')]
p.write_text('\n'.join(lines) + '\n')
PY

"$GODOT" --headless --path "$PROJECT" --export-release "Web" "$OUT/index.html"

# itch.io accepts a ZIP whose root contains index.html.
rm -f "$ROOT/build/coin-rush-web.zip"
(cd "$OUT" && zip -q -r "$ROOT/build/coin-rush-web.zip" . -x '.*')

echo "== done =="
du -sh "$OUT" "$ROOT/build/coin-rush-web.zip"
