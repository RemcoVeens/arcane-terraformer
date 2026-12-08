# ⚔️ Quest 4.5 — Chained Sigils
# 📖 Read: book/src/04_multiplying_sigil/05_chained_sigils.md
#
# Every STAFFED dome gets a keeper with a random name (that part is done).
# Now every keeper needs a commission — exactly one per keeper, no more, no less.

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

variable "domes" {
  description = "The domes of the district, by name."
  type = map(object({
    biome   = string
    staffed = bool
  }))
  default = {
    olympus = { biome = "alpine", staffed = true }
    tharsis = { biome = "desert", staffed = false }
    utopia  = { biome = "wetland", staffed = true }
  }
}

resource "random_pet" "keeper" {
  for_each = { for name, dome in var.domes : name => dome if dome.staffed }

  length = 2
}

# TODO 1: `local_file` "commission" — one per KEEPER. Don't repeat the filter
#   above: let for_each walk over the keeper resource itself.
#     filename = "${path.module}/out/commission-<dome name>.txt"
#     content  = "<keeper's name> keeps <dome name> (<biome>).\n"
#                 e.g. "brave-otter keeps olympus (alpine).\n"
#   Hint: here each.value is a whole random_pet object. The biome is in var.domes.

resource "local_file" "commission" {
  for_each = random_pet.keeper
  filename = "${path.module}/out/commission-${each.key}.txt"
  content  = "${each.value.id} keeps ${each.key} (${var.domes[each.key].biome}).\n"
}

# TODO 2: output `keepers` — a map from dome name to keeper name:
#           { olympus = "brave-otter", utopia = "calm-heron" }

output "keepers" {
  value = { for dome, pet in random_pet.keeper : dome => pet.id }
}
