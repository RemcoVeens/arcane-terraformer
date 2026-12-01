#!/usr/bin/env bash
# 🔍 The Oracle of Quest 2.0 — compares memory.txt with what the planet really remembers. Don't edit me.
set -u
command -v jq >/dev/null || { echo "✗ The Oracle needs jq to read the memory. Install it: sudo apt install jq"; exit 1; }
if [ ! -f terraform.tfstate ]; then
  echo "✗ The planet remembers nothing: there is no terraform.tfstate. Run: terraform apply"; exit 1
fi
if ! state=$(terraform show -json 2>/dev/null) || [ "$(echo "$state" | jq '.values.root_module.resources // [] | length')" = 0 ]; then
  echo "✗ terraform.tfstate exists but holds no resources. Run: terraform apply"; exit 1
fi
if [ ! -f memory.txt ]; then
  echo "✗ No memory.txt yet. Create it with four lines: resources, seed_hex, charter_sha256, vault_password."; exit 1
fi

truth() {  # address attribute
  echo "$state" | jq -r --arg a "$1" --arg k "$2" '.values.root_module.resources[] | select(.address == $a) | .values[$k]'
}
answer() {  # key → value from memory.txt, quotes and spaces stripped
  grep -E "^[[:space:]]*$1[[:space:]]*=" memory.txt | head -1 | sed -E 's/^[^=]*=[[:space:]]*//; s/[[:space:]]+$//; s/^"(.*)"$/\1/'
}

ok=1
compare() {  # key expected how-to-look
  local got; got=$(answer "$1")
  if [ -z "$got" ]; then
    echo "✗ memory.txt has no line '$1 = ...'"; ok=0
  elif [ "$got" != "$2" ]; then
    echo "✗ $1: you wrote '$got', but that is not what the planet remembers."
    echo "  Look again with: $3"; ok=0
  fi
}

compare resources "$(echo "$state" | jq '.values.root_module.resources | length')" "terraform state list"
compare seed_hex "$(truth random_id.seed hex)" "terraform state show random_id.seed"
compare charter_sha256 "$(truth local_file.charter content_sha256)" "terraform state show local_file.charter"
compare vault_password "$(truth random_password.vault result)" \
  "terraform show -json (state show hides it — the state itself does not)"

if [ $ok = 1 ]; then
  echo "🧠 You read the Memory of the Planet — including its secrets. Guard terraform.tfstate like a vault."
fi
[ $ok = 1 ]
