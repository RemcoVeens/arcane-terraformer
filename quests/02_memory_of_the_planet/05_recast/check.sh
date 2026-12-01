#!/usr/bin/env bash
# 🔍 The Oracle of Quest 2.5 — reads the ignitions log and the state. Don't edit me.
set -u
command -v jq >/dev/null || { echo "✗ The Oracle needs jq. Install it: sudo apt install jq"; exit 1; }
if [ ! -f terraform.tfstate ]; then
  echo "✗ The planet remembers nothing: there is no terraform.tfstate. Run: terraform apply"; exit 1
fi
state=$(terraform show -json 2>/dev/null)
val() { echo "$state" | jq -r --arg a "$1" --arg k "$2" '.values.root_module.resources[]? | select(.address == $a) | .values[$k]'; }
core=$(val terraform_data.reactor_core id)
seed=$(val random_id.colony_seed hex)
if [ -z "$core" ] || [ -z "$seed" ]; then
  echo "✗ The state has no reactor core or colony seed. Run: terraform apply"; exit 1
fi
log=out/ignitions.log
if [ ! -f "$log" ] || [ "$(grep -c '^core ' "$log")" -lt 2 ]; then
  echo "✗ The ignitions log shows fewer than two cores. Recast the core:"
  echo "  terraform apply -replace=terraform_data.reactor_core"; exit 1
fi
if [ "$(tail -1 "$log")" != "core $core seed $seed" ]; then
  echo "✗ The last ignition in $log is not the core the planet remembers ($core)."
  echo "  Did something go wrong mid-apply? Run terraform apply -replace=terraform_data.reactor_core once more."; exit 1
fi
if [ "$(grep -c "seed $seed\$" "$log")" -lt 2 ]; then
  echo "✗ Every recast should keep the SAME colony seed, but the log shows the seed changed."
  echo "  Did you destroy everything and apply again? Only the core should be recast:"
  echo "  terraform apply -replace=terraform_data.reactor_core"; exit 1
fi
if out=$(terraform plan -replace=random_id.colony_seed -input=false -no-color 2>&1); then
  echo "✗ The Engine would happily destroy the colony seed (terraform plan -replace=random_id.colony_seed works)."
  echo "  Add lifecycle { prevent_destroy = true } to random_id.colony_seed."; exit 1
fi
if ! echo "$out" | grep -q "prevent_destroy"; then
  echo "✗ terraform plan -replace=random_id.colony_seed failed, but not because of prevent_destroy:"
  echo "$out" | tail -10; exit 1
fi
terraform plan -detailed-exitcode -input=false -no-color >/dev/null 2>&1
case $? in
  0) echo "⚛️  The core was recast, the seed is warded. ($(grep -c '^core ' "$log") ignitions so far)" ;;
  2) echo "✗ terraform plan still wants to change something. Run terraform apply."; exit 1 ;;
  *) echo "✗ terraform plan failed. Run it yourself to see why."; exit 1 ;;
esac
