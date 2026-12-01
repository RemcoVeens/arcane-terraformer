#!/usr/bin/env bash
# 🔍 The Oracle of Quest 2.7 — casts legacy/ in a scratch planet, then scries your ritual against it. Don't edit me.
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
plan=$(terraform show -json refactor.tfplan)
ok=1
destroyed=$(echo "$plan" | jq -r '.resource_changes[] | select(.change.actions | index("delete")) | .address')
if [ -n "$destroyed" ]; then
  echo "✗ Against the legacy memory, the Engine would DESTROY:"; echo "$destroyed" | sed 's/^/    /'; ok=0
fi
relay=$(echo "$plan" | jq -c '[.resource_changes[] | select(.address == "local_file.old_relay") | .change.actions[]]')
if [ "$relay" != '["forget"]' ]; then
  echo "✗ local_file.old_relay should be forgotten (removed from state, file kept), but the planned actions are: ${relay/\[\]/none}"
  echo "  Use a removed block with lifecycle { destroy = false }."; ok=0
fi
importing=$(echo "$plan" | jq -r '.resource_changes[] | select(.address == "random_string.dome_code") | .change.importing.id // empty')
if [ "$importing" != "R3dD0m3s" ]; then
  echo "✗ random_string.dome_code should be imported from the id R3dD0m3s."; ok=0
fi
[ $ok = 1 ] && echo "📦 The old relay is handed to the Archivists, the settlers' code is adopted. Nothing was destroyed."
[ $ok = 1 ]
