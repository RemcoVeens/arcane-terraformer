#!/usr/bin/env bash
# 🔍 The Oracle of Quest 4.3 — casts the OLD ritual in a lab, swaps in yours, then abandons tharsis. Don't edit me.
set -u
here=$PWD
lab=$(mktemp -d)
trap 'rm -rf "$lab"' EXIT
cp "$here"/.terraform.lock.hcl "$lab"/ 2>/dev/null

# The ritual as it stood on Mars: three domes, raised with count.
cat >"$lab/main.tf" <<'RITUAL'
terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}
variable "domes" {
  type    = list(string)
  default = ["olympus", "tharsis", "utopia"]
}
resource "local_file" "dome" {
  count    = length(var.domes)
  filename = "${path.module}/out/${var.domes[count.index]}.txt"
  content  = "Dome ${var.domes[count.index]} stands.\n"
}
RITUAL

cd "$lab"
tf() { terraform "$@" -input=false -no-color 2>&1; }
summary() { echo "$1" | grep -E '^(Plan:|No changes)' | head -1; }
actions() { echo "$1" | grep -E '^  # .* (will be|must be|has moved)' | sed 's/^  # /    /'; }

out=$(tf init) || { echo "✗ The lab could not init:"; echo "$out"; exit 1; }
out=$(tf apply -auto-approve) || { echo "✗ The lab could not cast the old ritual:"; echo "$out"; exit 1; }

# 1. Swap in YOUR ritual. The three domes already stand: nothing may be destroyed.
rm -f "$lab"/*.tf
cp "$here"/*.tf "$lab"/
out=$(tf init) || { echo "✗ Your ritual could not init in the lab:"; echo "$out"; exit 1; }
plan=$(tf plan) || { echo "✗ terraform plan failed on your ritual:"; echo "$plan"; exit 1; }
if echo "$plan" | grep -E '^Plan:' | grep -qE ' [1-9][0-9]* to (add|change|destroy)'; then
  echo "✗ Your refactor would TOUCH the domes that already stand. The Engine plans:"
  actions "$plan"
  echo "  $(summary "$plan")"
  echo "  A refactor must move them, not unmake and re-raise them. Every old address"
  echo "  (local_file.dome[0], [1], [2]) needs a moved block to its new address — and"
  echo "  filename and content must stay exactly the same."
  exit 1
fi
out=$(tf apply -auto-approve) || { echo "✗ Applying your ritual in the lab failed:"; echo "$out"; exit 1; }

# 2. The council abandons tharsis, the dome in the middle.
plan=$(tf plan -var 'domes=["olympus","utopia"]') || { echo "✗ terraform plan failed:"; echo "$plan"; exit 1; }
if ! echo "$plan" | grep -q '^Plan: 0 to add, 0 to change, 1 to destroy'; then
  echo "✗ Abandoning ONE dome (tharsis) should unmake ONE dome. But the Engine plans:"
  actions "$plan"
  echo "  $(summary "$plan")"
  echo "  With count, every dome after tharsis shifts down one index, so the Engine"
  echo "  thinks utopia's slot [1] changed and slot [2] disappeared. Key the domes by"
  echo "  name with for_each and only tharsis goes."
  exit 1
fi
if ! echo "$plan" | grep -qF 'local_file.dome["tharsis"] will be destroyed'; then
  echo "✗ One dome would be unmade, but not local_file.dome[\"tharsis\"]:"
  actions "$plan"
  exit 1
fi
echo "🏛️  The domes moved without a scratch, and abandoning tharsis unmakes only tharsis:"
actions "$plan"