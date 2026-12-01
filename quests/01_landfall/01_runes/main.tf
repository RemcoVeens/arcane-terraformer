# ⚔️ Quest 1.1 — The Grammar of Runes
# 📖 Read: book/src/01_landfall/01_runes.md
#
# ❌ The scribe who copied this ritual was in a hurry. The Engine can't even
# read it. Fix the five mistakes marked with TODO — one at a time, running
# `just quest` after each fix and reading the error it gives you.

output "colony_name" {
  # TODO 1: strings use double quotes
  value = 'Ares Prime'
}

output "crew_size" {
  # TODO 2: every argument is `name = value`
  value 12
}

output "oxygen_ok" {
  # TODO 3: booleans are lowercase
  value = True
}

output "crew" {
  # TODO 4: a list needs commas between its items
  value = ["Ilya" "Noor" "Tomas"]
}

output "supplies" {
  value = {
    water = 400
    seeds = 37
  }
# TODO 5: something is missing at the end of this block
