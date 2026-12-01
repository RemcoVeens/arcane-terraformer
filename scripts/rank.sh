#!/usr/bin/env bash
# Prints your XP and terraformer rank based on quests/progress.txt.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
PROGRESS=quests/progress.txt

total_quests=0; total_projects=0
for d in quests/[0-9][0-9]_*/[0-9][0-9]_*/; do
  [ -d "$d" ] || continue
  case "$d" in *_project_*) total_projects=$((total_projects+1));; *) total_quests=$((total_quests+1));; esac
done

quests=0; projects=0
if [ -f "$PROGRESS" ]; then
  projects=$(grep -c '_project_' "$PROGRESS" || true)
  quests=$(( $(grep -c . "$PROGRESS" || true) - projects ))
fi
current=$(scripts/quest.sh --current)
[ -n "$current" ] || current="— (all done!)"

xp=$((quests*10 + projects*50))
max=$((total_quests*10 + total_projects*50))
# Rank thresholds scale with the size of the course; the last rank needs every quest.
ranks=(0 "🕯️  Dust Apprentice" $((max*15/100)) "🌱 Seed Initiate" $((max*30/100)) "💧 Water Adept" \
       $((max*50/100)) "🌬️  Atmosphere Conjurer" $((max*75/100)) "🔥 Core Sorcerer" "$max" "🌍 Worldshaper")
rank="${ranks[1]}"; next=""
for ((i=0; i<${#ranks[@]}; i+=2)); do
  if (( xp >= ranks[i] )); then rank="${ranks[i+1]}"; else next="${ranks[i+1]} at ${ranks[i]} XP"; break; fi
done

width=30
filled=$(( max > 0 ? xp * width / max : 0 ))
bar=""; for ((i=0; i<width; i++)); do if (( i < filled )); then bar+="█"; else bar+="░"; fi; done

M=$'\e[31m'; G=$'\e[33m'; B=$'\e[1m'; R=$'\e[0m'
echo
echo "${M}  ╔══════════════════════════════════════════╗${R}"
echo "${M}  ║${R}${B}      ✦  THE TERRAFORMER'S LEDGER  ✦      ${R}${M}║${R}"
echo "${M}  ╚══════════════════════════════════════════╝${R}"
echo
echo "   Rank      ${B}${rank}${R}"
echo "   XP        ${G}${xp}${R} / ${max}"
echo "   Mars      ${M}${bar}${R}"
echo "   Quests    ${quests} / ${total_quests}    Projects  ${projects} / ${total_projects}"
echo "   Current   ${current}"
[ -n "$next" ] && echo "   Next rank ${next}"
echo
