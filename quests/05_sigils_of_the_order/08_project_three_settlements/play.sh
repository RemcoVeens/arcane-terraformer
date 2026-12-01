#!/usr/bin/env bash
echo
echo "🏘️  The settlements of the Order:"
find out -type f | sort | sed 's/^/   /'
echo
for f in out/*/census.json; do
  if command -v jq >/dev/null; then jq -c . "$f"; else cat "$f"; echo; fi
done
echo
echo "👥 Total population: $(terraform output -raw total_population)"
echo
echo "Try: terraform state list   — every resource lives under module.settlement[\"<key>\"]"
