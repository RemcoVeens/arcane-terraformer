# 🏗️ Project 4.9 — The Dome District
# 📖 Read: book/src/04_multiplying_sigil/09_project_dome_district.md
#
# Everything from Chapter 4, in one ritual: a whole district of domes raised
# from ONE map. Three files:
#   variables.tf — the district's specification, guarded by wards
#   main.tf      — this file: the domes, their keepers, the shield generator, the map
#   outputs.tf   — what the district echoes back
# The book page has the full specification. The Gatekeepers in tests/ are the
# exact contract. When it passes: `just play 4` to raise the district for real.

# TODO 2: a terraform block — Terraform >= 1.7, providers local (~> 2.5) and random (~> 3.6)
terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}


# TODO 3: locals
#   total_capacity — the sum of all dome capacities
#   shielded       — the sorted list of names of the shielded domes
locals {
  total_capacity = sum([for name, d in var.domes : d.capacity])
  shiedled       = [for name, d in var.domes : name if d.shielded]
}

# TODO 4: random_pet "keeper" — one per dome, two words long
resource "random_pet" "keeper" {
  for_each = { for name, d in var.domes : name => d }
  length   = 2
}

# TODO 5: local_file "dome" — one per KEEPER (chain the for_each!)
#   filename = out/domes/<dome name>.txt
#   content  = "<name>: <biome> dome for <capacity> souls, kept by <keeper>.\n"
resource "local_file" "dome" {
  for_each = random_pet.keeper
  filename = "${path.module}/out/domes/${each.key}.txt"
  content  = "${each.key}: ${var.domes[each.key].biome} dome for ${var.domes[each.key].capacity} souls, kept by ${each.value.id}.\n"
}

# TODO 6: local_file "shield_generator" — exists only in storm season, and only
#   when at least one dome is shielded.
#   filename = out/shield-generator.txt
#   content  = "Shielding: <shielded dome names, joined with ", ">\n"
resource "local_file" "shield_generator" {
  count    = var.storm_season && length(local.shiedled) > 0 ? 1 : 0
  filename = "${path.module}/out/shield-generator.txt"
  content  = "Shielding: ${join(", ", local.shiedled)}\n"
}


# TODO 7: local_file "district_map" — out/district.json, the jsonencode() of:
#   district         — the district name
#   population       — the population
#   total_capacity   — local.total_capacity
#   domes            — a map: dome name → { biome, capacity, shielded, keeper }
#   shield_generator — the shield generator's filename, or null when there is none
# with a POSTCONDITION: the total_capacity in the map's own content (self) must
# be at least the population. Name both numbers in the error message.

resource "local_file" "district_map" {
  filename = "${path.module}/out/district.json"
  content = jsonencode({
    district       = var.district
    population     = var.population
    total_capacity = local.total_capacity
    domes = { for name, keeper in random_pet.keeper : name => {
      biome    = var.domes[name].biome
      capacity = var.domes[name].capacity
      shielded = var.domes[name].shielded
      keeper   = keeper.id
      }
    }
    shield_generator = one(local_file.shield_generator[*].filename)
  })
  lifecycle {
    postcondition {
      condition     = jsondecode(self.content).total_capacity >= var.population
      error_message = "Total capacity ${jsondecode(self.content).total_capacity} is less than the population ${var.population}."
    }
  }

}

# TODO 8: a check block `elbow_room`: the population should be at most 90% of
#   the total capacity. A crowded district is an omen, not a disaster.

check "elbow_room" {
  assert {
    condition     = local.total_capacity * 0.9 > var.population
    error_message = "to many man "
  }
}
