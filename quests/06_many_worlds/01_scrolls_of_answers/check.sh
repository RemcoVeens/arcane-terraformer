#!/usr/bin/env bash
# 🔍 The Oracle of Quest 6.1 — checks which scroll holds which answer. Don't edit me.
set -u
ok=1
if grep -q 'default' variables.tf; then
  echo "✗ variables.tf has a default now. Defaults are for sensible fallbacks — these answers belong in the .tfvars scrolls."
  ok=0
fi
has() { [ -f "$1" ] && grep -Eq "^[[:space:]]*$2[[:space:]]*=" "$1"; }
for v in colony_name crew; do
  has terraform.tfvars "$v" || { echo "✗ terraform.tfvars should set $v."; ok=0; }
done
for v in landing_site domes; do
  has landing.auto.tfvars "$v" || { echo "✗ landing.auto.tfvars should set $v."; ok=0; }
done
[ $ok = 1 ] && echo "📜 The Engine reads the scrolls by itself."
[ $ok = 1 ]
