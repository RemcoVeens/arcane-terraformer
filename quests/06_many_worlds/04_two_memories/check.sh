#!/usr/bin/env bash
# 🔍 The Oracle of Quest 6.4 — inspects both memories. Don't edit me.
set -u
grep -v '^[[:space:]]*#' main.tf | grep -Eq 'backend[[:space:]]+"local"[[:space:]]*\{[[:space:]]*\}' || {
  echo "✗ main.tf should declare an empty backend: backend \"local\" {} — the path comes from the .backend.hcl files."; exit 1; }
for w in dev prod; do
  f=$w.backend.hcl
  grep -Eq "^[[:space:]]*path[[:space:]]*=[[:space:]]*\"memories/$w.tfstate\"" "$f" 2>/dev/null || {
    echo "✗ $f should contain: path = \"memories/$w.tfstate\""; exit 1; }
done
gov() {  # world → governor id stored in that memory
  jq -r '.outputs.governor.value // empty' "memories/$1.tfstate" 2>/dev/null
}
wld() { jq -r '.outputs.world.value // empty' "memories/$1.tfstate" 2>/dev/null; }
for w in dev prod; do
  [ -s "memories/$w.tfstate" ] || { echo "✗ memories/$w.tfstate doesn't exist. Init with -backend-config=$w.backend.hcl and apply -var world=$w."; exit 1; }
  [ "$(wld "$w")" = "$w" ] || { echo "✗ memories/$w.tfstate remembers world = \"$(wld "$w")\". Apply it with -var world=$w."; exit 1; }
  [[ "$(gov "$w")" == "$w-"* ]] || { echo "✗ memories/$w.tfstate has no $w governor. Apply it with -var world=$w."; exit 1; }
done
cur=$(jq -r '.backend.config.path // empty' .terraform/terraform.tfstate 2>/dev/null)
case "$cur" in
  memories/dev.tfstate|memories/prod.tfstate) ;;
  *) echo "✗ The folder is configured for memory '${cur:-terraform.tfstate}'. Run terraform init -reconfigure -backend-config=prod.backend.hcl"; exit 1 ;;
esac
if [ -s terraform.tfstate ] && [ "$(jq '.resources | length' terraform.tfstate 2>/dev/null)" != 0 ]; then
  echo "✗ There is also a ./terraform.tfstate with resources in it — a third, stray memory. Destroy it (init -reconfigure without -backend-config, terraform destroy -var world=dev), or delete it if you're sure."; exit 1
fi
echo "🌗 Two worlds, two memories: $(gov dev) governs dev, $(gov prod) governs prod. (Configured now: $cur)"
