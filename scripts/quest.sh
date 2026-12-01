#!/usr/bin/env bash
# 🔴 The Quest Runner — checks your current quest, opens the next one when it passes.
#
#   scripts/quest.sh                 check the current quest (first one not yet solved)
#   scripts/quest.sh 2 3             check quest 2.3 (chapter 2, quest 3)
#   scripts/quest.sh --recheck       re-check every quest you already solved
#   scripts/quest.sh --current       print the current quest's path and exit
#   scripts/quest.sh --dir PATH      run the gates on any folder (no progress is recorded)
#
# Gates, in order (the first one that fails stops the run):
#   1. terraform fmt -check   — the glyphs must be in order
#   2. terraform init         — summon the providers
#   3. terraform validate     — the ritual must make sense
#   4. terraform test         — the Gatekeepers in tests/*.tftest.hcl
#   5. ./check.sh             — only for some quests: checks what you did on the command line
set -uo pipefail
cd "$(git rev-parse --show-toplevel)"

PROGRESS=quests/progress.txt
touch "$PROGRESS"
export TF_PLUGIN_CACHE_DIR="${TF_PLUGIN_CACHE_DIR:-$HOME/.terraform.d/plugin-cache}"
export TF_IN_AUTOMATION=1
# Reuse cached providers even when a quest has no lock file yet (keeps you offline-capable).
export TF_PLUGIN_CACHE_MAY_BREAK_DEPENDENCY_LOCK_FILE=true
mkdir -p "$TF_PLUGIN_CACHE_DIR"

R=$'\e[31m'; G=$'\e[32m'; Y=$'\e[33m'; B=$'\e[1m'; D=$'\e[2m'; N=$'\e[0m'

all_quests() { ls -d quests/[0-9][0-9]_*/[0-9][0-9]_*/ 2>/dev/null | sed 's:/$::' | sort; }
is_solved() { grep -qxF "$1" "$PROGRESS"; }
current_quest() { for q in $(all_quests); do is_solved "$q" || { echo "$q"; return; }; done; }
label() { local c e; c=$(basename "$(dirname "$1")"); e=$(basename "$1")
  if [[ $c =~ ^[0-9][0-9]_ && $e =~ ^[0-9][0-9]_ ]]; then echo "$((10#${c:0:2})).$((10#${e:0:2})) ${e:3}"; else echo "$e"; fi; }
book_page() { echo "book/src/${1#quests/}.md"; }

fail() {  # gate-name, output
  echo "${R}${B}✗ $1${N}"
  echo "$2" | sed 's/^/  │ /'
  echo
  echo "${Y}The Gatekeepers are not satisfied.${N} Read the message above — errors are your teachers."
  echo "${D}Stuck? The 🔮 hints are at the bottom of the book page.${N}"
  exit 1
}

check_quest() {  # quest dir → exits 1 on failure
  local q=$1 out
  echo "${B}⚔️  Quest $(label "$q")${N}   ${D}$q${N}"
  pushd "$q" >/dev/null

  if ! out=$(terraform fmt -check -diff -recursive -no-color 2>&1); then
    if echo "$out" | grep -q 'Error:'; then fail "syntax — the Engine cannot even read this ritual" "$out"; fi
    fail "fmt — the glyphs are out of order. Run: terraform fmt -recursive" "$out"
  fi
  echo "  ${G}✓${N} fmt"

  out=$(terraform init -input=false -no-color 2>&1) || fail "init — the providers or sigils (modules) would not come" "$out"
  echo "  ${G}✓${N} init"

  out=$(terraform validate -no-color 2>&1) || fail "validate — the ritual is malformed" "$out"
  echo "  ${G}✓${N} validate"

  if ls tests/*.tftest.hcl >/dev/null 2>&1; then
    out=$(terraform test -no-color 2>&1) || fail "test — a Gatekeeper blocks your way" "$out"
    echo "  ${G}✓${N} test  ${D}(runs: $(echo "$out" | grep -c "^  run "))${N}"
  fi

  if [ -x check.sh ]; then
    out=$(./check.sh 2>&1) || fail "check — the Oracle inspects your work" "$out"
    echo "  ${G}✓${N} check"
  fi

  popd >/dev/null
}

mark_solved() { is_solved "$1" || echo "$1" >>"$PROGRESS"; }

case "${1:-}" in
  --dir)
    [ -d "${2:-}" ] || { echo "usage: $0 --dir PATH"; exit 2; }
    check_quest "$2"; exit 0 ;;
  --current)
    q=$(current_quest); [ -n "$q" ] && echo "$q"; exit 0 ;;
  --recheck)
    n=0
    for q in $(all_quests); do is_solved "$q" || continue; check_quest "$q"; n=$((n + 1)); echo; done
    echo "${G}${B}All $n solved quests still stand.${N}"; exit 0 ;;
  [0-9]*)
    [ $# -eq 2 ] || { echo "usage: $0 CHAPTER QUEST   e.g. $0 2 3"; exit 2; }
    q=$(ls -d "quests/$(printf %02d "$1")"_*/"$(printf %02d "$2")"_* 2>/dev/null | head -1)
    [ -n "$q" ] || { echo "No quest $1.$2"; exit 2; } ;;
  "")
    q=$(current_quest)
    if [ -z "$q" ]; then
      echo "${G}${B}🌍 Every quest is complete. Mars breathes. You are a Worldshaper.${N}"; exit 0
    fi ;;
  *) sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac

check_quest "$q"
mark_solved "$q"
echo
echo "${G}${B}✦ The Gatekeepers bow. Quest $(label "$q") complete!${N}"
next=$(current_quest)
if [ -n "$next" ]; then
  echo "  Next: ${B}Quest $(label "$next")${N}"
  echo "    📖 $(book_page "$next")"
  echo "    ⚔️  $next/"
else
  echo "${G}${B}🌍 That was the last one. Mars breathes. You are a Worldshaper.${N}"
fi
