#!/usr/bin/env bash
echo
cat out/atmosphere-report.md
echo
echo "🤖 Summary for the machines (out/summary.json):"
if command -v jq >/dev/null; then jq . out/summary.json; else cat out/summary.json; echo; fi
