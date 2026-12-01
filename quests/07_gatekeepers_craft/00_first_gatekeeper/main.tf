# ⚔️ Quest 7.0 — The First Gatekeeper
# 📖 Read: book/src/07_gatekeepers_craft/00_first_gatekeeper.md
#
# You have been promoted. From now on YOU write the Gatekeepers.
#
# This ritual is correct — don't change it. It computes the supplies a
# colony needs. Your job is in tests/oxygen.tftest.hcl: write tests that
# PASS on this ritual and FAIL on every buggy copy of it.
#
# The Oracle (check.sh) keeps a few such buggy copies — "mutants" — and runs
# your tests against each of them. Every mutant your tests don't catch is a
# bug that would have reached the planet.

variable "crew_size" {
  description = "Number of colonists in the habitat."
  type        = number
  default     = 4
}

variable "days" {
  description = "Days until the next supply drop."
  type        = number
  default     = 30
}

locals {
  # One kg of oxygen per colonist per day — plus one reserve day, always.
  oxygen_kg = var.crew_size * (var.days + 1)

  # Three litres of water per colonist per day.
  water_l = var.crew_size * var.days * 3

  # Up to six colonists fit in a small habitat.
  habitat = var.crew_size <= 6 ? "small" : "large"
}

output "oxygen_kg" {
  value = local.oxygen_kg
}

output "water_l" {
  value = local.water_l
}

output "habitat" {
  value = local.habitat
}
