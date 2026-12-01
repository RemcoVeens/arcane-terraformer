#!/usr/bin/env bash
echo
cat out/beacon.txt
echo
echo "📜 Manifest (out/manifest.json):"
if command -v jq >/dev/null; then jq . out/manifest.json; else cat out/manifest.json; echo; fi
