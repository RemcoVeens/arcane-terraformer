#!/usr/bin/env bash
# 🔍 The Oracle of Quest 2.6 — casts legacy/ in a scratch planet, then scries your ritual against it. Don't edit me.
set -u
command -v jq >/dev/null || { echo "✗ The Oracle needs jq. Install it: sudo apt install jq"; exit 1; }
export TF_PLUGIN_CACHE_DIR="${TF_PLUGIN_CACHE_DIR:-$HOME/.terraform.d/plugin-cache}"
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
cp legacy/*.tf "$work/"
(cd "$work" && terraform init -input=false -no-color && terraform apply -auto-approve -input=false -no-color) >"$work/legacy.log" 2>&1 \
  || { echo "✗ The legacy ritual failed to cast (that's not your fault):"; tail -15 "$work/legacy.log"; exit 1; }
rm "$work"/*.tf
cp ./*.tf "$work/"
cd "$work"
terraform init -input=false -no-color >/dev/null 2>&1 || { echo "✗ terraform init failed for your ritual."; exit 1; }
if ! out=$(terraform plan -out=refactor.tfplan -input=false -no-color 2>&1); then
  echo "✗ Scrying your ritual against the legacy memory failed:"; echo "$out" | tail -20; exit 1
fi
changes=$(terraform show -json refactor.tfplan | jq -r '.resource_changes[] | select(.change.actions != ["no-op"]) | "\(.change.actions | join("+"))  \(.address)"')
moves=$(terraform show -json refactor.tfplan | jq -r '.resource_changes[] | select(.previous_address != null) | "  \(.previous_address) → \(.address)"')
if [ -n "$changes" ]; then
  echo "✗ Your refactor is not harmless. Against the legacy memory, the Engine would:"
  echo "$changes" | sed -e 's/^delete+create/REPLACE/' -e 's/^create+delete/REPLACE/' -e 's/^delete/DESTROY/' -e 's/^create/CREATE /' -e 's/^update/UPDATE /' -e 's/^/  /'
  if [ -n "$moves" ]; then echo "Moves it already understood:"; echo "$moves"; fi
  echo "Every legacy address that is DESTROYED needs a moved block to the new address that is CREATED."
  exit 1
fi
echo "🏷️  Everything renamed, nothing destroyed:"
echo "$moves"
