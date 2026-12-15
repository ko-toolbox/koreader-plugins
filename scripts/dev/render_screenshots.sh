#!/usr/bin/env bash
# Render the README screenshots of every plugin in the manifest, in English and
# French, from scripts/dev/scenes/<id>.lua when it exists (else the start screen).
#
#   scripts/dev/render_screenshots.sh                 # preview into $WORK/screenshots/
#   scripts/dev/render_screenshots.sh --write         # write into <plugin>/images/
#   scripts/dev/render_screenshots.sh --write sudoku chess   # only these ids
#
# Output names: <name>.png (English) and <name>_fr.png (French), where <name> is
# the first images/*.png the plugin's README shows. 1080x1440 at 300 dpi, SEED=7.
# Needs the KOReader emulator (KOREADER_EMU, see scripts/dev/README.md).
# Writes files only; it never commits or pushes. Then review them, and rebuild the
# site (ko-toolbox.github.io: python3 build.py) so it picks them up.
set -uo pipefail

REPO="$(cd "$(dirname "$0")/../.." && pwd)"
WRITE=0
ids=()
for a in "$@"; do
  case "$a" in
    --write) WRITE=1 ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    *) ids+=("$a") ;;
  esac
done

PREVIEW="${WORK:-${TMPDIR:-/tmp}/koplugins-dev}/screenshots"
mkdir -p "$PREVIEW"
cd "$REPO"

# id<TAB>dir for every manifest plugin (or only the ids given).
list=$(python3 - "${ids[@]}" <<'EOF'
import json, sys
want = set(sys.argv[1:])
for p in json.load(open("manifest.json"))["plugins"]:
    if not want or p["id"] in want:
        print(p["id"] + "\t" + p["dir"])
EOF
)

# No game screen to render (tools), or a story file the repo does not ship:
# their images are made by hand. textadventure renders when STORY is set.
MANUAL=" bookdrop dashboard opdsdir pluginmanager textadventure "

ok=0; failed=(); skipped=()
while IFS=$'\t' read -r id dir; do
  [ -z "$id" ] && continue
  if [[ "$MANUAL" == *" $id "* ]] && ! { [ "$id" = textadventure ] && [ -n "${STORY:-}" ]; }; then
    skipped+=("$id"); continue
  fi
  name=$(grep -oE 'images/[A-Za-z0-9_.-]+\.png' "$dir/README.md" 2>/dev/null | head -1 | sed 's#images/##; s#\.png$##')
  [ -z "$name" ] && name="$id"
  scene="$REPO/scripts/dev/scenes/$id.lua"
  for lang in en fr; do
    file="$name.png"; [ "$lang" = fr ] && file="${name}_fr.png"
    tmp="$PREVIEW/$file"
    rm -f "$tmp"
    envs=(RENDER_DPI=300 SEED=7)
    [ -f "$scene" ] && envs+=("STATE_FILE=$scene")
    env "${envs[@]}" timeout 120 "$REPO/scripts/dev/kolua.sh" render_screen.lua "$id" "$tmp" 1080 1440 "$lang" >/dev/null 2>&1
    if [ -s "$tmp" ]; then
      ok=$((ok + 1))
      if [ "$WRITE" = 1 ]; then mkdir -p "$dir/images" && cp "$tmp" "$dir/images/$file"; fi
    else
      failed+=("$id ($lang)")
    fi
  done
done <<<"$list"

echo "Rendered: $ok   Failed: ${#failed[@]}   Skipped (hand-made images): ${skipped[*]:-none}"
for f in "${failed[@]:-}"; do [ -n "$f" ] && echo "  $f"; done
if [ "$WRITE" = 1 ]; then echo "Written into <plugin>/images/"; else echo "Preview in $PREVIEW (add --write to update the plugins)"; fi
[ "${#failed[@]}" -eq 0 ]
