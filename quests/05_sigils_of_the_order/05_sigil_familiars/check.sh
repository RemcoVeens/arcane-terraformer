#!/usr/bin/env bash
# 🔍 The Oracle of Quest 5.5 — checks the providers the outpost sigil declares. Don't edit me.
set -u
ok=1

if grep -Eq '^[[:space:]]*provider[[:space:]]+"' modules/outpost/*.tf; then
  echo "✗ modules/outpost still contains a provider block. Child modules don't configure providers:"
  echo "  the root does, and passes them down."
  ok=0
fi

# The part of `terraform providers` that belongs to the outpost sigil.
tree=$(terraform providers -no-color 2>&1 | sed -n '/module\.outpost/,$p')
for want in "local:~> 2.5" "random:~> 3.6"; do
  name=${want%%:*}; ver=${want#*:}
  got=$(echo "$tree" | grep -o "provider\[registry.terraform.io/hashicorp/$name\].*" | head -1 | sed 's/^[^]]*\] *//')
  if [ "$got" != "$ver" ]; then
    echo "✗ module.outpost requires provider \"$name\" with version '${got:-<none>}', expected '$ver'."
    echo "  Declare it in a terraform { required_providers { ... } } block inside modules/outpost."
    ok=0
  fi
done

if ! grep -Eq 'required_version[[:space:]]*=[[:space:]]*">=[[:space:]]*1\.7"' modules/outpost/*.tf; then
  echo "✗ modules/outpost should say which Engine it works with: required_version = \">= 1.7\""
  ok=0
fi

[ $ok = 1 ] && echo "The outposts' familiars are declared, and the root commands them."
[ $ok = 1 ]
