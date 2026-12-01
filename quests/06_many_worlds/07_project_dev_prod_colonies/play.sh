#!/usr/bin/env bash
echo
echo "🪐 Current workspace: $(terraform workspace show)"
for d in out/*/; do
  [ -d "$d" ] || continue
  echo
  echo "── world: $(basename "$d") ──"
  ls -l "$d" | tail -n +2 | awk '{print "  " $1 "  " $NF}'
  if command -v jq >/dev/null; then jq -c . "$d/manifest.json" 2>/dev/null | sed 's/^/  📜 /'; fi
done
echo
echo "Workspaces (* = selected):"
terraform workspace list | sed '/^$/d; s/^/  /'
