# ⚔️ Quest 4.4 — From Lists to Maps
# 📖 Read: book/src/04_multiplying_sigil/04_lists_to_maps.md
#
# The crew roster arrives as a LIST of objects — that's how humans write
# rosters, and how most APIs and YAML files hand them to you.
# ❌ But for_each refuses it. `terraform validate` tells you why.

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "crew" {
  description = "The crew roster. Names are unique."
  type = list(object({
    name = string
    role = string
    dome = string
  }))
  default = [
    { name = "ilya", role = "commander", dome = "olympus" },
    { name = "noor", role = "botanist", dome = "tharsis" },
    { name = "tomas", role = "geomancer", dome = "olympus" },
  ]
}

locals {
  # TODO 1: turn var.crew into a MAP keyed by each crew member's name,
  #         whose values are the whole crew objects:
  #           { ilya = { name = "ilya", role = "commander", dome = "olympus" }, noor = {...}, ... }
  crew_by_name = { for c in var.crew : c.name => c }
}

resource "local_file" "quarters" {
  # TODO 2: use the map from TODO 1 instead.
  for_each = local.crew_by_name

  filename = "${path.module}/out/quarters-${each.key}.txt"
  content  = "${each.value.name}, ${each.value.role}, sleeps in ${each.value.dome}.\n"
}

# TODO 3: output `dome_rosters` — for every dome, the list of names of the crew
#         who sleep there:  { olympus = ["ilya", "tomas"], tharsis = ["noor"] }
#         Two crew members share a dome: you'll need the grouping mode `...`
output "dome_rosters" {
  value = { for c in var.crew : c.dome => c.name... }
}
