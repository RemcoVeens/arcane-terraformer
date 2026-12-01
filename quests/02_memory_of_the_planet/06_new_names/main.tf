# ⚔️ Quest 2.6 — New Names
# 📖 Read: book/src/02_memory_of_the_planet/06_new_names.md
#
# The first colonists named things p1, dome_a, thing… The ritual has been
# rewritten (below) with proper names and one `for_each` instead of
# copy-paste. But the OLD ritual (legacy/main.tf) is what's live, and the
# planet remembers the old addresses. Applying this as it is would DESTROY
# every dome and build new ones. Try it: `just quest` — the Oracle casts the
# legacy ritual in a scratch planet and scries your version against it.
#
# for_each makes one instance per key; their addresses look like
#   local_file.dome["north"]
#
# TODO: add `moved` blocks (one per renamed resource instance: five of them)
# so that the refactor destroys NOTHING and creates NOTHING.
# Don't change the resources below.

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

locals {
  domes = toset(["north", "south"])
}

resource "random_pet" "keeper" {
  for_each = local.domes
}
moved {
  from = random_pet.p1
  to   = random_pet.keeper["north"]
}
moved {
  from = random_pet.p2
  to   = random_pet.keeper["south"]
}
moved {
  from = local_file.dome_a
  to   = local_file.dome["north"]
}
moved {
  from = local_file.dome_b
  to   = local_file.dome["south"]
}
moved {
  from = terraform_data.thing
  to   = terraform_data.beacon
}


resource "local_file" "dome" {
  for_each = local.domes

  filename = "${path.module}/out/domes/${each.key}.txt"
  content  = "${title(each.key)} dome, kept by ${random_pet.keeper[each.key].id}\n"
}

resource "terraform_data" "beacon" {
  input = "beacon of the domes"
}
