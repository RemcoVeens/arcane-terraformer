#!/usr/bin/env bash
# 🔍 The Oracle of Quest 7.3 — runs YOUR fixed tests against buggy copies of the ritual. Don't edit me.
set -u
TEST=tests/beacon.tftest.hcl
MIN_RUNS=3
NEED=(
  'run[[:space:]]+"tuning"::Keep the run named "tuning".'
  'run[[:space:]]+"the_beacon_speaks"::Keep the run named "the_beacon_speaks".'
  'run[[:space:]]+"retune"::Keep the run named "retune".'
)
if [ -f "$TEST" ]; then
  code=$(grep -vE '^[[:space:]]*(#|//)' "$TEST")
  asserts=$(echo "$code" | grep -cE '^[[:space:]]*assert[[:space:]]*\{')
  plans=$(echo "$code" | grep -cE '^[[:space:]]*command[[:space:]]*=[[:space:]]*plan')
  [ "$asserts" -ge 6 ] || { echo "✗ The file had 6 asserts; now it has $asserts. Move them, don't delete them."; exit 1; }
  [ "$plans" -ge 2 ] || { echo "✗ Only $plans run(s) left with command = plan. Plans are cheap and safe: keep at least two."; exit 1; }
fi

# ─── The Oracle's craft (the same in every quest of this chapter) ───────────
R=$'\e[31m'; G=$'\e[32m'; D=$'\e[2m'; N=$'\e[0m'

if [ ! -f "$TEST" ]; then
  echo "✗ $TEST is missing. Your Gatekeepers live there — don't rename it."; exit 1
fi

# 1. Is there a real Gatekeeper at all? (comments don't count)
code=$(grep -vE '^[[:space:]]*(#|//)' "$TEST")
runs=$(echo "$code" | grep -cE '^[[:space:]]*run[[:space:]]+"')
if [ "$runs" -lt "$MIN_RUNS" ]; then
  echo "✗ $TEST has $runs run block(s). The Oracle wants at least $MIN_RUNS."
  echo "  Read the TODOs in that file: each one asks for a run."; exit 1
fi
for need in "${NEED[@]}"; do
  re=${need%%::*}; msg=${need#*::}
  echo "$code" | grep -qE "$re" || { echo "✗ $msg"; exit 1; }
done
if grep -nE '\.mutants|\.tf\b' "$TEST" | grep -vE '^[0-9]+:[[:space:]]*(#|//)'; then
  echo "✗ Gatekeepers judge what a ritual *does*, not what its source code looks like."
  echo "  Don't read .tf files or the mutants from your tests."; exit 1
fi

# 2. Let loose the mutants: copies of this ritual with one bug each.
#    Your Gatekeepers must FAIL on every one of them.
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
here=$PWD
copy_to() {
  mkdir -p "$1"
  tar -C "$here" --exclude=./.mutants --exclude=out \
    --exclude='terraform.tfstate*' --exclude='*.tfplan' -cf - . | tar -C "$1" -xf -
}
trial() {  # name, mutant dir ("" = the true ritual)
  local d="$tmp/$1"
  copy_to "$d"
  if [ -n "$2" ]; then cp -a "$2/." "$d/"; rm -f "$d/BUG"; fi
  cd "$d" || exit
  # The runner's init gate already summoned the providers; reuse them.
  : >"$tmp/$1.init"
  if [ ! -d .terraform ] && ! terraform init -input=false -no-color >"$tmp/$1.init" 2>&1; then
    echo init >"$tmp/$1.res"; return
  fi
  terraform test -no-color >"$tmp/$1.log" 2>&1
  echo $? >"$tmp/$1.res"
}

trial __true__ "" &
for m in .mutants/*/; do
  m=${m%/}; trial "$(basename "$m")" "$m" &
done
wait

if [ "$(cat "$tmp/__true__.res")" != 0 ]; then
  echo "✗ The Oracle could not reproduce your passing tests in a fresh copy of this quest:"
  cat "$tmp/__true__.init" "$tmp/__true__.log" 2>/dev/null | tail -20 | sed 's/^/  │ /'
  exit 1
fi

killed=0; total=0; survivors=()
for m in .mutants/*/; do
  m=${m%/}; name=$(basename "$m"); total=$((total + 1))
  case "$(cat "$tmp/$name.res")" in
    0) survivors+=("$name") ;;
    init) echo "✗ The Oracle could not even summon mutant $name:"; sed 's/^/  │ /' "$tmp/$name.init" | tail -10; exit 1 ;;
    *) killed=$((killed + 1)); echo "  ${G}☠${N} mutant ${D}$name${N} caught" ;;
  esac
done

if [ ${#survivors[@]} -gt 0 ]; then
  for name in "${survivors[@]}"; do
    echo "${R}✗ Mutant \"$name\" survived:${N} $(cat ".mutants/$name/BUG")"
  done
  echo
  echo "Your Gatekeepers caught $killed of $total mutants. A bug like the one above"
  echo "would slip past them into the world. Add a run or an assert that fails on it,"
  echo "while still passing on the true ritual."
  exit 1
fi
echo "All $total mutants caught. Your Gatekeepers are worthy."
