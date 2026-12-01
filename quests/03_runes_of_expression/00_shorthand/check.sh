#!/usr/bin/env bash
# 🔍 The Oracle of Quest 3.0 — counts how often you wrote the same incantation. Don't edit me.
set -u
ok=1
for fn in "replace(" "upper("; do
  n=$(grep -v '^[[:space:]]*#' main.tf | grep -oF "$fn" | wc -l)
  if [ "$n" != 1 ]; then
    echo "✗ \`$fn\` appears $n times in main.tf (outside comments). Write it once, in a local, and reference the local everywhere else."
    ok=0
  fi
done
[ $ok = 1 ] && echo "Written once, used everywhere. No more drift."
[ $ok = 1 ]
