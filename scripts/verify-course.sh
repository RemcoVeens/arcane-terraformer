#!/usr/bin/env bash
# 🧪 Author tool: proves every quest FAILS as shipped and PASSES once solved.
#
#   SOLUTIONS=/path/to/solutions scripts/verify-course.sh [quest-path-prefix]
#
# $SOLUTIONS mirrors this repo: $SOLUTIONS/quests/NN_chapter/NN_quest/ holds the
# files that replace (or add to) the starter files, and optionally `solve.sh`,
# which is run inside the solved copy before the gates (for command-line quests).
# Solutions are deliberately NOT part of this repository.
set -uo pipefail
cd "$(git rev-parse --show-toplevel)"
: "${SOLUTIONS:?set SOLUTIONS to the solutions directory}"
# Copies have no lock file; without this, parallel inits rewrite cached provider binaries ("text file busy").
export TF_PLUGIN_CACHE_MAY_BREAK_DEPENDENCY_LOCK_FILE=true
root=$PWD; prefix=${1:-quests/}
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
bad=0; n=0
printf '%-55s %-8s %-8s\n' QUEST STARTER SOLVED
for q in $(ls -d quests/[0-9][0-9]_*/[0-9][0-9]_*/ | sed 's:/$::' | sort); do
  [[ $q == $prefix* ]] || continue
  n=$((n + 1))
  rm -rf "$tmp/s" "$tmp/x"; mkdir -p "$tmp/s" "$tmp/x"
  rsync -a --exclude .terraform --exclude '*.tfstate*' --exclude '*.tfplan' --exclude out --exclude .terraform.lock.hcl "$q/" "$tmp/s/"
  cp -a "$tmp/s/." "$tmp/x/"
  if "$root/scripts/quest.sh" --dir "$tmp/s" >"$tmp/starter.log" 2>&1; then st="PASS✗"; bad=1; else st="fail✓"; fi
  if [ -d "$SOLUTIONS/$q" ]; then
    cp -a "$SOLUTIONS/$q/." "$tmp/x/"
    ok=1
    if [ -x "$tmp/x/solve.sh" ]; then (cd "$tmp/x" && ./solve.sh) >"$tmp/solve.log" 2>&1 || ok=0; rm -f "$tmp/x/solve.sh"; fi
    if [ $ok = 1 ] && "$root/scripts/quest.sh" --dir "$tmp/x" >"$tmp/solved.log" 2>&1; then so="pass✓"; else so="FAIL✗"; bad=1; fi
  else
    so="NO-SOL✗"; bad=1
  fi
  printf '%-55s %-8s %-8s\n' "$q" "$st" "$so"
  if [[ $so == FAIL* ]]; then sed 's/^/    /' "$tmp/solved.log" 2>/dev/null | tail -25; [ -f "$tmp/solve.log" ] && tail -5 "$tmp/solve.log"; fi
  rm -f "$tmp/solve.log"
done
echo; [ $bad = 0 ] && echo "✓ all $n quests behave" || echo "✗ some quests misbehave"
exit $bad
