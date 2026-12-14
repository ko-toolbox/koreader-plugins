#!/usr/bin/env bash
# Dry run of the move of the KOReader repos from the personal account to an organisation.
# Read-only: it only queries GitHub and prints the transfer calls it would make.
# It has no apply mode on purpose; see docs/dev/MIGRATION-ORG.md for the plan.
#
# Usage: scripts/transfer-to-org.sh <org> [phase]
#   phase: pilot | 1 | 2 | all (default: all)
set -euo pipefail

OWNER="t2ym5u"
ORG="${1:?usage: $0 <org> [pilot|1|2|all]}"
PHASE="${2:-all}"

# Pilot: an archived plugin, to check how raw.githubusercontent.com and api.github.com
# answer for a transferred repo before moving anything in use.
PILOT=(startmenu.koplugin)
# Phase 2: the index whose manifest URL is hard-coded in pluginmanager.koplugin (pmutil.lua).
PHASE2=(koreader-plugins)
EXTRA=(game-common sudoku-common koreader-user-patches koreader-dictionaries)

all_repos=$(gh repo list "$OWNER" --limit 1000 \
  --json name,isArchived,isFork,visibility \
  --jq '.[] | [.name, .isArchived, .isFork, .visibility] | @tsv')

phase1=()
while IFS=$'\t' read -r name _ _ _; do
  [[ "$name" == *.koplugin ]] || continue
  [[ " ${PILOT[*]} " == *" $name "* ]] && continue
  phase1+=("$name")
done <<<"$all_repos"
phase1+=("${EXTRA[@]}")

case "$PHASE" in
  pilot) selected=("${PILOT[@]}") ;;
  1) selected=("${phase1[@]}") ;;
  2) selected=("${PHASE2[@]}") ;;
  all) selected=("${PILOT[@]}" "${phase1[@]}" "${PHASE2[@]}") ;;
  *) echo "unknown phase: $PHASE" >&2; exit 2 ;;
esac

echo "# Dry run: $OWNER -> $ORG, phase $PHASE, ${#selected[@]} repos"
if gh api "orgs/$ORG" --jq .login >/dev/null 2>&1; then
  echo "# Organisation $ORG: found"
else
  echo "# Organisation $ORG: NOT FOUND (create it first)"
fi

blocking=0
for name in "${selected[@]}"; do
  info=$(awk -F'\t' -v n="$name" '$1 == n { print $2 "\t" $3 "\t" $4 }' <<<"$all_repos")
  if [[ -z "$info" ]]; then
    echo "# SKIP $name: not found under $OWNER"; blocking=$((blocking + 1)); continue
  fi
  IFS=$'\t' read -r archived fork visibility <<<"$info"
  notes=()
  [[ "$archived" == true ]] && notes+=("archived")
  [[ "$fork" == true ]] && notes+=("fork")
  [[ "$visibility" != PUBLIC ]] && notes+=("$visibility")
  if gh api "repos/$ORG/$name" --jq .full_name >/dev/null 2>&1; then
    echo "# CONFLICT $name: $ORG/$name already exists"; blocking=$((blocking + 1)); continue
  fi
  echo "gh api -X POST repos/$OWNER/$name/transfer -f new_owner=$ORG${notes:+  # ${notes[*]}}"
done

echo "# $blocking blocking issue(s)"
