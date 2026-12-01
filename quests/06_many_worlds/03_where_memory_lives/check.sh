#!/usr/bin/env bash
# 🔍 The Oracle of Quest 6.3 — checks where the Memory of the Planet lives. Don't edit me.
set -u
want=memory/colony.tfstate
cfg=$(jq -c '.backend // empty' .terraform/terraform.tfstate 2>/dev/null)
if [ -z "$cfg" ]; then
  echo "✗ No backend is configured. Declare backend \"local\" { path = \"$want\" } in the terraform block and run terraform init -migrate-state."; exit 1
fi
if [ "$(echo "$cfg" | jq -r .type)" != local ] || [ "$(echo "$cfg" | jq -r .config.path)" != "$want" ]; then
  echo "✗ The backend is $(echo "$cfg" | jq -c '{type, path: .config.path}'), expected a local backend with path \"$want\"."; exit 1
fi
if [ ! -s "$want" ]; then
  echo "✗ $want does not exist (or is empty). Did terraform init -migrate-state finish, and did you ever apply?"; exit 1
fi
if ! terraform state list 2>/dev/null | grep -qx random_pet.founder; then
  echo "✗ The memory in $want holds no founder. Apply first, then migrate."; exit 1
fi
if [ -s terraform.tfstate ] && [ "$(jq '.resources | length' terraform.tfstate 2>/dev/null)" != 0 ]; then
  echo "✗ ./terraform.tfstate still holds the world. The memory was copied by hand or not moved: use terraform init -migrate-state."; exit 1
fi
terraform plan -detailed-exitcode -input=false -no-color >/dev/null 2>&1
case $? in
  0) echo "🏛️  The archive remembers $(terraform output -raw founder)." ;;
  2) echo "✗ terraform plan wants to change something — the archive doesn't remember everything. Apply until plan says \"No changes.\""; exit 1 ;;
  *) echo "✗ terraform plan failed. Run it yourself to see why."; exit 1 ;;
esac
