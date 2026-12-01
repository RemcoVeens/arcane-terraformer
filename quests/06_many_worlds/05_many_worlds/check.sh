#!/usr/bin/env bash
# 🔍 The Oracle of Quest 6.5 — visits every world. Don't edit me.
set -u
list=$(terraform workspace list 2>&1)
for w in dev prod; do
  echo "$list" | grep -Eq "^[* ] +$w\$" || { echo "✗ There is no workspace \"$w\". Create it: terraform workspace new $w"; exit 1; }
  [ -s "terraform.tfstate.d/$w/terraform.tfstate" ] || {
    echo "✗ terraform.tfstate.d/$w/terraform.tfstate is missing: the $w world was never cast. terraform workspace select $w && terraform apply"; exit 1; }
done
# TF_WORKSPACE picks a workspace for one command, without changing your selection.
out() { TF_WORKSPACE=$1 terraform output -raw "$2" 2>/dev/null; }
for w in dev prod; do
  want=1; [ $w = prod ] && want=5
  [ "$(out $w world)" = "$w" ] || { echo "✗ The $w world remembers world = \"$(out $w world)\". Fix TODO 1 and apply again in $w."; exit 1; }
  [ "$(out $w domes)" = "$want" ] || { echo "✗ The $w world remembers $(out $w domes) domes, expected $want. Apply again in $w."; exit 1; }
  [ -f "out/$w/colony.txt" ] || { echo "✗ out/$w/colony.txt is missing. Apply again in the $w workspace."; exit 1; }
  TF_WORKSPACE=$w terraform plan -detailed-exitcode -input=false -no-color >/dev/null 2>&1
  [ $? = 0 ] || { echo "✗ In workspace $w, terraform plan still wants to change something. Select it and apply."; exit 1; }
done
echo "🪐 Two worlds, one ritual: dev has $(out dev domes) dome, prod has $(out prod domes). You are in: $(terraform workspace show)"
