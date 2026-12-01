#!/usr/bin/env bash
# 🔍 The Oracle of Quest 2.8 — inspects the state and its backups. Don't edit me.
set -u
command -v jq >/dev/null || { echo "✗ The Oracle needs jq. Install it: sudo apt install jq"; exit 1; }
if [ ! -f terraform.tfstate ]; then
  echo "✗ The planet remembers nothing: there is no terraform.tfstate. Start with: terraform apply"; exit 1
fi
if grep -Eq '^[[:space:]]*(moved|removed)[[:space:]]*\{' ./*.tf; then
  echo "✗ This quest is about the state CLI: remove the moved/removed blocks and use terraform state mv / state rm."; exit 1
fi
list=$(terraform state list 2>&1)
has() { echo "$list" | grep -qxF "$1"; }
if has random_pet.scribe; then
  echo "✗ The planet still remembers random_pet.scribe. Rename it in main.tf, then: terraform state mv random_pet.scribe random_pet.chronicler"; exit 1
fi
if ! has random_pet.chronicler; then
  echo "✗ The planet does not remember random_pet.chronicler."; exit 1
fi
if has local_file.draft; then
  echo "✗ The planet still remembers local_file.draft. Delete its block from main.tf and make the Engine forget it with terraform state rm."; exit 1
fi
if [ ! -f out/draft.txt ]; then
  echo "✗ out/draft.txt is gone! The draft had to stay on disk — forgotten, not destroyed."
  echo "  To start over: terraform destroy, rm -f terraform.tfstate*, restore main.tf (git checkout), and begin again."; exit 1
fi
name=$(terraform show -json | jq -r '.values.root_module.resources[] | select(.address == "random_pet.chronicler") | .values.id')
found=0
for b in terraform.tfstate.*.backup; do
  [ -f "$b" ] || continue
  old=$(jq -r '.resources[]? | select(.mode == "managed" and .type == "random_pet" and .name == "scribe") | .instances[0].attributes.id' "$b")
  [ "$old" = "$name" ] && found=1
done
if [ $found = 0 ]; then
  echo "✗ The chronicler ($name) is not the old scribe: no state backup shows a scribe with that name."
  echo "  It looks like the scribe was destroyed and a new pet created. Use terraform state mv, so the name survives."
  echo "  To start over: terraform destroy, rm -f terraform.tfstate*, restore main.tf (git checkout), and begin again."; exit 1
fi
terraform plan -detailed-exitcode -input=false -no-color >/dev/null 2>&1
case $? in
  0) echo "✍️  The scribe is now the chronicler ($name), the draft is forgotten but kept. Hands steady." ;;
  2) echo "✗ terraform plan still wants to change something. Run it and read: does main.tf match the memory?"; exit 1 ;;
  *) echo "✗ terraform plan failed. Run it yourself to see why."; exit 1 ;;
esac
