#!/usr/bin/env bash
echo
echo "🏙️  The domes:"
cat out/domes/*.txt | sed 's/^/   /'
echo
[ -f out/shield-generator.txt ] && echo "🛡️  $(cat out/shield-generator.txt)" && echo
echo "🗺️  District map (out/district.json):"
if command -v jq >/dev/null; then jq . out/district.json; else cat out/district.json; echo; fi
