#!/usr/bin/env bash
echo
echo "🏠 The Habitat Registry:"
for f in out/habitats/*.json; do
  [ -f "$f" ] || continue
  printf '  %-12s ' "$(basename "$f" .json)"
  if command -v jq >/dev/null; then jq -c . "$f"; else cat "$f"; echo; fi
done
echo
echo "Bump key_epoch (terraform apply -var key_epoch=2 -var-file=play.tfvars) and watch only the key rotate."
