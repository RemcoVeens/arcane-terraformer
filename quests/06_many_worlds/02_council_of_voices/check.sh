#!/usr/bin/env bash
# 🔍 The Oracle of Quest 6.2 — reads what the planet remembers. Don't edit me.
set -u
if [ ! -f terraform.tfstate ] || ! terraform state list 2>/dev/null | grep -qx terraform_data.council; then
  echo "✗ The planet remembers no council: cast the ritual first (terraform apply …)."; exit 1
fi
json=$(terraform output -json 2>/dev/null) || { echo "✗ terraform output -json failed. Run it yourself to see why."; exit 1; }
val() { echo "$json" | jq -r ".$1.value"; }
ok=1
[ "$(val world)" = prod ] || { echo "✗ world is \"$(val world)\", expected \"prod\". Only prod.tfvars says so — and it is only read with -var-file."; ok=0; }
[ "$(val domes)" = 9 ] || { echo "✗ domes is $(val domes), expected 9. -var-file beats every *.auto.tfvars file."; ok=0; }
[ "$(val shift)" = dawn ] || { echo "✗ shift is \"$(val shift)\", expected \"dawn\". No file says dawn, so you must say it — and AFTER -var-file, because the last flag wins."; ok=0; }
[ "$(val commander)" = Noor ] || { echo "✗ commander is \"$(val commander)\", expected \"Noor\". Try the environment: TF_VAR_commander=Noor"; ok=0; }
[ $ok = 1 ] || exit 1
if [ ! -f out/report.json ]; then
  echo "✗ No out/report.json. Run: mkdir -p out && terraform output -json > out/report.json"; exit 1
fi
if ! jq -e . out/report.json >/dev/null 2>&1; then
  echo "✗ out/report.json is not valid JSON. Use terraform output -json (not plain terraform output)."; exit 1
fi
if [ "$(jq -S 'map_values(.value)' out/report.json)" != "$(echo "$json" | jq -S 'map_values(.value)')" ]; then
  echo "✗ out/report.json doesn't match the current outputs. Write it again after your last apply."; exit 1
fi
echo "🗳️  The council has spoken: $(jq -r '.commander.value' out/report.json) commands $(jq -r '.domes.value' out/report.json) domes in $(jq -r '.world.value' out/report.json), at $(jq -r '.shift.value' out/report.json)."
