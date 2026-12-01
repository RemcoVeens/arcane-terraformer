#!/usr/bin/env bash
# 🔍 The Oracle of Quest 1.2 — checks which providers the ritual requires. Don't edit me.
set -u
ok=1
providers=$(terraform providers -no-color 2>&1)
constraint() { echo "$providers" | grep -o "provider\[registry.terraform.io/hashicorp/$1\].*" | head -1 | sed 's/^[^]]*\] *//'; }

for want in "local:~> 2.5" "random:~> 3.6"; do
  name=${want%%:*}; ver=${want#*:}
  got=$(constraint "$name")
  if [ "$got" != "$ver" ]; then
    echo "✗ provider \"$name\": the ritual requires version '${got:-<none>}', expected '$ver'."
    echo "  Is it in required_providers with source = \"hashicorp/$name\" and version = \"$ver\"?"
    ok=0
  fi
done

if ! grep -Eq 'required_version[[:space:]]*=[[:space:]]*">=[[:space:]]*1\.7"' main.tf; then
  echo "✗ The terraform block should say: required_version = \">= 1.7\""
  ok=0
fi
[ $ok = 1 ] && echo "The familiars are bound and pinned."
[ $ok = 1 ]
