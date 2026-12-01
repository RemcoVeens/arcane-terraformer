#!/usr/bin/env bash
# 🔍 The Oracle of Quest 2.4 — redesigns the shelter in a scratch planet and watches the order. Don't edit me.
set -u
command -v jq >/dev/null || { echo "✗ The Oracle needs jq. Install it: sudo apt install jq"; exit 1; }
export TF_PLUGIN_CACHE_DIR="${TF_PLUGIN_CACHE_DIR:-$HOME/.terraform.d/plugin-cache}"
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
cp ./*.tf "$work/"
cd "$work"
terraform init -input=false -no-color >/dev/null 2>&1 || { echo "✗ terraform init failed in the scratch planet."; exit 1; }
if ! out=$(terraform apply -auto-approve -input=false -no-color 2>&1); then
  echo "✗ The first apply failed:"; echo "$out" | tail -15; exit 1
fi
if ! out=$(terraform plan -var 'design=lava tube' -out=redesign.tfplan -input=false -no-color 2>&1); then
  echo "✗ Planning the redesign failed:"; echo "$out" | tail -15; exit 1
fi
actions=$(terraform show -json redesign.tfplan | jq -c '[.resource_changes[] | select(.address == "local_file.shelter") | .change.actions[]]')
case $actions in
  '["create","delete"]') echo "🏠 New shelter first, then the old one comes down. Nobody freezes." ;;
  '["delete","create"]') echo "✗ The redesign DESTROYS the old shelter first, then creates the new one."
                         echo "  The colonists freeze in between. Add lifecycle { create_before_destroy = true }."; exit 1 ;;
  *) echo "✗ Expected the redesign to replace local_file.shelter, but the planned actions are: $actions"; exit 1 ;;
esac
