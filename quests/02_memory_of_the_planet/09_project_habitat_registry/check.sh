#!/usr/bin/env bash
# 🔍 The Oracle of Project 2.9 — casts legacy/ in a scratch planet, then scries your registry against it. Don't edit me.
set -u
command -v jq >/dev/null || { echo "✗ The Oracle needs jq. Install it: sudo apt install jq"; exit 1; }
export TF_PLUGIN_CACHE_DIR="${TF_PLUGIN_CACHE_DIR:-$HOME/.terraform.d/plugin-cache}"
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
cp legacy/*.tf "$work/"
(cd "$work" && terraform init -input=false -no-color && terraform apply -auto-approve -input=false -no-color) >"$work/legacy.log" 2>&1 \
  || { echo "✗ The legacy registry failed to cast (that's not your fault):"; tail -15 "$work/legacy.log"; exit 1; }
rm "$work"/*.tf
cp ./*.tf "$work/"
cd "$work"
terraform init -input=false -no-color >/dev/null 2>&1 || { echo "✗ terraform init failed for your registry."; exit 1; }
if ! out=$(terraform plan -out=refactor.tfplan -input=false -no-color 2>&1); then
  echo "✗ Scrying your registry against the legacy memory failed:"; echo "$out" | tail -20; exit 1
fi
plan=$(terraform show -json refactor.tfplan)
ok=1
bad=$(echo "$plan" | jq -r '.resource_changes[] | select(.change.actions | index("delete") or index("update")) | "\(.change.actions | join("+"))  \(.address)"')
if [ -n "$bad" ]; then
  echo "✗ Against the live (legacy) registry, the Engine would:"
  echo "$bad" | sed -e 's/^delete+create/REPLACE/' -e 's/^create+delete/REPLACE/' -e 's/^delete/DESTROY/' -e 's/^update/UPDATE /' -e 's/^/    /'
  ok=0
fi
for a in random_pet.gamma_name local_file.gamma; do
  got=$(echo "$plan" | jq -c --arg a "$a" '[.resource_changes[] | select(.address == $a) | .change.actions[]]')
  if [ "$got" != '["forget"]' ]; then
    echo "✗ $a (decommissioned) should be forgotten, file left on disk — planned: ${got/\[\]/nothing}"; ok=0
  fi
done
created=$(echo "$plan" | jq -r '.resource_changes[] | select(.change.actions == ["create"]) | .address' | sort | tr '\n' ' ')
want='local_file.habitat["delta"] random_pet.name["delta"] terraform_data.key_epoch '
if [ $ok = 1 ] && [ "$created" != "$want" ]; then
  echo "✗ Only delta and the key_epoch are new. The Engine would create: $created"; ok=0
fi
if [ $ok = 1 ]; then
  echo "🏠 The registry was refactored with zero destroys:"
  echo "$plan" | jq -r '.resource_changes[] | select(.previous_address != null) | "    \(.previous_address) → \(.address)"'
  echo "    forgotten: random_pet.gamma_name, local_file.gamma · new: $created"
fi
[ $ok = 1 ]
