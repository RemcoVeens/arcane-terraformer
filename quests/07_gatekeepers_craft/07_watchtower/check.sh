#!/usr/bin/env bash
# 🔍 The Oracle of Quest 7.7 — runs YOUR pipeline on good and bad changes. Don't edit me.
set -u
R=$'\e[31m'; G=$'\e[32m'; D=$'\e[2m'; N=$'\e[0m'

[ -f ci.sh ] || { echo "✗ ci.sh is missing."; exit 1; }
[ -x ci.sh ] || { echo "✗ ci.sh is not executable. Run: chmod +x ci.sh"; exit 1; }
code=$(grep -vE '^[[:space:]]*#' ci.sh)

# 1. The stages, in order.
last=0
for stage in "fmt::terraform fmt" "init::terraform init" "validate::terraform validate" \
             "unit tests::terraform test.*-filter" "plan::terraform plan"; do
  name=${stage%%::*}; re=${stage#*::}
  line=$(echo "$code" | grep -nE "$re" | head -1 | cut -d: -f1)
  [ -n "$line" ] || { echo "✗ No $name stage in ci.sh (looked for: $re)."; exit 1; }
  [ "$line" -gt "$last" ] || { echo "✗ The $name stage comes too early in ci.sh. Order: fmt, init, validate, unit tests, all tests, plan."; exit 1; }
  last=$line
done
echo "$code" | grep -qE 'terraform fmt.*-check' || { echo "✗ The fmt stage must only CHECK: terraform fmt -check (a pipeline never rewrites your files)."; exit 1; }
echo "$code" | grep -qE 'terraform fmt.*-recursive' || { echo "✗ The fmt stage should look into every folder: -recursive."; exit 1; }
echo "$code" | grep -qE -- '-filter[= ]+tests/unit\.tftest\.hcl' || { echo "✗ The unit-test stage should run only tests/unit.tftest.hcl (-filter=...)."; exit 1; }
alltests=$(echo "$code" | grep -E 'terraform test' | grep -vc -- '-filter')
[ "$alltests" -ge 1 ] || { echo "✗ After the unit tests, run ALL the tests (terraform test without -filter)."; exit 1; }
echo "$code" | grep -qE 'terraform plan.*-var-file[= ]+ci\.tfvars' || { echo "✗ The plan stage should use the values in ci.tfvars (-var-file=ci.tfvars)."; exit 1; }
echo "$code" | grep -E 'terraform (init|plan)' | grep -qv -- '-input=false' &&
  { echo "✗ A pipeline has nobody to answer questions: give init and plan -input=false."; exit 1; }

# 2. Run the pipeline on the true ritual, and on five bad changes.
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
here=$PWD
trial() {  # name, mutant dir ("" = the true ritual)
  local d="$tmp/$1"; mkdir -p "$d"
  tar -C "$here" --exclude=./.mutants --exclude=./.terraform --exclude=out \
    --exclude='terraform.tfstate*' --exclude='*.tfplan' -cf - . | tar -C "$d" -xf -
  if [ -n "$2" ]; then cp -a "$2/." "$d/"; rm -f "$d/BUG"; fi
  (cd "$d" && ./ci.sh) >"$tmp/$1.log" 2>&1
  echo $? >"$tmp/$1.res"
}
trial __true__ "" &
for m in .mutants/*/; do m=${m%/}; trial "$(basename "$m")" "$m" & done
wait

if [ "$(cat "$tmp/__true__.res")" != 0 ]; then
  echo "✗ On a fresh copy of this (correct) quest, ci.sh fails. Its last words:"
  tail -20 "$tmp/__true__.log" | sed 's/^/  │ /'
  exit 1
fi
echo "  ${G}✓${N} the pipeline passes the true ritual"

survivors=0
for m in .mutants/*/; do
  m=${m%/}; name=$(basename "$m")
  if [ "$(cat "$tmp/$name.res")" = 0 ]; then
    echo "${R}✗ ci.sh let a bad change through:${N} $(cat "$m/BUG")"
    survivors=$((survivors + 1))
  else
    echo "  ${G}☠${N} bad change ${D}$name${N} stopped"
  fi
done
[ $survivors = 0 ] || { echo; echo "Does ci.sh stop at the first failure, and does it run every stage?"; exit 1; }
echo "The Watchtower stands. Nothing unchecked reaches the planet."
