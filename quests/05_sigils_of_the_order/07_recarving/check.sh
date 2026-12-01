#!/usr/bin/env bash
# 🔍 The Oracle of Quest 5.7 — proves the refactor destroys nothing. Don't edit me.
#
# It casts the OLD ritual (tests/legacy/main.tf) in a scratch folder, then
# drops your ritual on top of that state and scries: only moves are allowed.
set -u
here=$PWD
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

cp tests/legacy/main.tf "$tmp/main.tf"
if ! (cd "$tmp" && terraform init -input=false -no-color && terraform apply -auto-approve -input=false -no-color) >"$tmp/legacy.log" 2>&1; then
  echo "✗ The Oracle could not cast the old ritual. Its log:"; cat "$tmp/legacy.log"; exit 1
fi

# Replace the old ritual by yours (state and out/ stay: the colony is "live").
rm -f "$tmp"/*.tf
cp "$here"/*.tf "$tmp/"
cp -r "$here/modules" "$tmp/modules"
if ! (cd "$tmp" && terraform init -input=false -no-color) >"$tmp/init.log" 2>&1; then
  echo "✗ terraform init failed on your ritual:"; cat "$tmp/init.log"; exit 1
fi
if ! plan=$(cd "$tmp" && terraform plan -input=false -no-color 2>&1); then
  echo "✗ terraform plan failed on top of the old state:"; echo "$plan"; exit 1
fi

bad=$(echo "$plan" | grep -E '^  # .* (will be destroyed|must be replaced|will be created)' | sed 's/^  # /    /')
if [ -n "$bad" ]; then
  echo "✗ On top of the live colony, your refactor would do this:"
  echo "$bad"
  if echo "$plan" | grep -q 'must be replaced'; then
    echo "  Something is REPLACED: an argument changed. Compare the paths and contents with the old ritual —"
    echo "  out_dir must give exactly the same filename as before (\"./out/...\")."
  else
    echo "  The Engine thinks the old resources are gone and new ones appeared."
    echo "  Tell it they MOVED: moved { from = <old address>  to = module.hab.<type>.<name> }"
  fi
  exit 1
fi

moves=$(echo "$plan" | grep -c 'has moved to')
if [ "$moves" -ne 3 ]; then
  echo "✗ Expected the plan to show 3 moves into module.hab, it shows $moves. The plan:"
  echo "$plan" | sed 's/^/    /'
  exit 1
fi
if ! echo "$plan" | grep -qE 'Plan: 0 to add, 0 to change, 0 to destroy|No changes'; then
  echo "✗ The plan should change nothing (only moves). The plan:"
  echo "$plan" | sed 's/^/    /'
  exit 1
fi
echo "🔁 Three resources moved into the sigil — nothing unmade. The colonists never noticed."
