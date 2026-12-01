# ⚔️ Quest 5.7 — Recarving Without Unmaking
# 📖 Read: book/src/05_sigils_of_the_order/07_recarving.md
#
# This ritual was written before the Order had sigils, and it is ALREADY CAST:
# colonists live in this habitat. The Order wants it to use the standard
# habitat sigil (modules/habitat/ — complete, read it). But a careless refactor
# makes the Engine destroy the habitat and build a new one — with a new name.
#
# Before you start, cast the old ritual yourself so you can watch:
#     terraform init && terraform apply        (note the habitat's name)
#
# TODO 1: replace the three resources below with ONE module call:
#           module "hab" { source = "./modules/habitat"  out_dir = ... }
#         The file paths must stay EXACTLY the same as now.
# TODO 2: make output "habitat_name" read the module's `name` output.
# TODO 3: tell the Engine where each resource went: one `moved` block each.
#
# Then `terraform plan`: it should only say "has moved to", and
# "0 to add, 0 to change, 0 to destroy". The Oracle checks exactly that, by
# casting the old ritual in a scratch folder and planning yours on top.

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

resource "random_pet" "habitat_name" {
  prefix = "hab"
}

resource "local_file" "habitat" {
  filename = "${path.module}/out/habitat.txt"
  content  = "🏠 Habitat ${random_pet.habitat_name.id} stands.\n"
}

resource "local_file" "logbook" {
  filename = "${path.module}/out/logbook.txt"
  content  = "📓 Day 1 in ${random_pet.habitat_name.id}.\n"
}

output "habitat_name" {
  value = random_pet.habitat_name.id
}
