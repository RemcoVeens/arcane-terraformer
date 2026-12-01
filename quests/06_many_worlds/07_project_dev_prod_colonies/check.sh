#!/usr/bin/env bash
# 🔍 The Oracle of Project 6.7 — visits both colonies. Don't edit me.
set -u
[ -s orbital/terraform.tfstate ] || { echo "✗ The orbital stack was never cast: cd orbital && terraform init && terraform apply"; exit 1; }
for f in terraform.tfvars terraform.tfvars.json *.auto.tfvars *.auto.tfvars.json; do
  [ -e "$f" ] && { echo "✗ $f is read automatically — by EVERY world and by the tests. Per-world answers belong in dev.tfvars / prod.tfvars."; exit 1; }
done
for w in dev prod; do
  [ -f $w.tfvars ] || { echo "✗ There is no $w.tfvars. Write the $w world's answers in it."; exit 1; }
done
grep -Eq '^[[:space:]]*protected[[:space:]]*=[[:space:]]*true' prod.tfvars || { echo "✗ prod.tfvars should make prod protected = true."; exit 1; }

list=$(terraform workspace list 2>&1)
for w in dev prod; do
  echo "$list" | grep -Eq "^[* ] +$w\$" || { echo "✗ There is no workspace \"$w\". terraform workspace new $w"; exit 1; }
  [ -s "terraform.tfstate.d/$w/terraform.tfstate" ] || {
    echo "✗ The $w world was never cast: terraform workspace select $w && terraform apply -var-file=$w.tfvars"; exit 1; }
  env=$(TF_WORKSPACE=$w terraform output -raw environment 2>/dev/null)
  if [ "$env" != "$w" ]; then
    echo "✗ The $w WORKSPACE remembers environment = \"$env\" — you cast the wrong scroll in it!"
    echo "  terraform workspace select $w && terraform apply -var-file=$w.tfvars  (that's the classic accident this layout must prevent)"; exit 1
  fi
  TF_WORKSPACE=$w terraform plan -detailed-exitcode -input=false -no-color -var-file=$w.tfvars >/dev/null 2>&1
  case $? in
    0) ;;
    2) echo "✗ In workspace $w, terraform plan -var-file=$w.tfvars wants changes. Apply it."; exit 1 ;;
    *) echo "✗ In workspace $w, terraform plan -var-file=$w.tfvars fails. Run it yourself to see why."; exit 1 ;;
  esac
done
[ -f out/prod/vault.json ] || { echo "✗ The prod world has no vault (out/prod/vault.json)."; exit 1; }
[ ! -e out/dev/vault.json ] || { echo "✗ The dev world has a vault — dev should not be protected."; exit 1; }
echo "🌍 Two colonies, one ritual: dev docks at $(TF_WORKSPACE=dev terraform output -raw docking_port), prod at $(TF_WORKSPACE=prod terraform output -raw docking_port) — sealed and backed up."
