#!/usr/bin/env bash
# 🔍 The Oracle of Quest 1.4 — checks that YOU cast the ritual. Don't edit me.
set -u
if [ ! -f landing.tfplan ]; then
  echo "✗ No saved plan found. Run: terraform plan -out=landing.tfplan"; exit 1
fi
if ! terraform show landing.tfplan >/dev/null 2>&1; then
  echo "✗ landing.tfplan exists but the Engine can't read it as a plan. Create it with terraform plan -out=landing.tfplan"; exit 1
fi
if [ ! -f terraform.tfstate ]; then
  echo "✗ The planet remembers nothing: there is no terraform.tfstate. Run: terraform apply landing.tfplan"; exit 1
fi
list=$(terraform state list 2>&1)
for r in random_pet.expedition local_file.flag; do
  echo "$list" | grep -qx "$r" || { echo "✗ The state does not contain $r. Did the apply finish?"; exit 1; }
done
if [ ! -f out/flag.txt ]; then
  echo "✗ The state says the flag exists, but out/flag.txt is gone! Something deleted it behind the Engine's back."
  echo "  Run terraform plan to see how the Engine notices, then terraform apply to fix it."; exit 1
fi
terraform plan -detailed-exitcode -input=false -no-color >/dev/null 2>&1
case $? in
  0) echo "🚩 The flag stands, and the planet remembers it." ;;
  2) echo "✗ terraform plan still wants to change something. Apply until plan says \"No changes.\""; exit 1 ;;
  *) echo "✗ terraform plan failed. Run it yourself to see why."; exit 1 ;;
esac
