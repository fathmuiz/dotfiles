#!/usr/bin/env bash
# Sanity-check every script and structured config in this repo.
# Run before opening a pull request: ./scripts/check.sh
set -euo pipefail
cd "$(dirname "$0")/.."

echo "== bash scripts =="
bash -n install.sh scripts/check.sh \
  home/.local/bin/ai-off \
  home/.local/bin/power-profile-auto.sh \
  home/.local/bin/skwd-live-reload

echo "== sh scripts =="
sh -n home/.local/bin/matugen \
  home/.local/bin/suara-ke-hp \
  home/.local/bin/suara-ke-hp-mati

echo "== python helpers =="
python3 - <<'PY'
import pathlib
for name in ("home/.local/bin/audiorelay-capture-fix",
             "home/.local/bin/spotify-keep-awake"):
    compile(pathlib.Path(name).read_text(), name, "exec")
PY

echo "== JSON configs =="
for f in home/.mytheme.omp.json \
  home/.config/skwd-wall-v2/config.json \
  home/.config/matugen/templates/colors.json \
  home/.local/share/kwin/scripts/music-layout-shortcut/metadata.json \
  home/.local/share/kwin/scripts/spotify-opacity/metadata.json; do
  python3 -m json.tool "$f" > /dev/null
done

echo "== KWin scripts =="
if command -v node > /dev/null; then
  node --check home/.local/share/kwin/scripts/music-layout-shortcut/contents/code/main.js
  node --check home/.local/share/kwin/scripts/spotify-opacity/contents/code/main.js
else
  echo "node not found, skipping KWin script check"
fi

echo "All checks passed."
