# 🏗️ Project 2.9 — The Habitat Registry
# 📖 Read: book/src/02_memory_of_the_planet/09_project_habitat_registry.md
#
# Below is a copy of the registry as it is live today (identical to
# legacy/main.tf). One copy-pasted block per habitat: it doesn't scale.
# Refactor it into v2 — the book page has the full specification:
#
# TODO 1: one random_pet "name" and one local_file "habitat", both with
#         for_each = var.habitats (variables.tf), producing EXACTLY the same
#         files as today for alpha and beta.
# TODO 2: rename random_password.key to random_password.registry_key, and
#         make it rotate (be replaced) whenever var.key_epoch changes — via a
#         terraform_data "key_epoch" and replace_triggered_by. (Not keepers:
#         adding keepers to a live key would replace it right now.)
# TODO 3: gamma is decommissioned: it is not in var.habitats anymore. The
#         Engine must forget its name and its file, and leave the file on disk.
# TODO 4: moved blocks, so that NOTHING live gets destroyed.
# TODO 5: the outputs in outputs.tf.
#
# The Oracle checks the refactor against legacy/: zero destroys allowed.
# Only new things may be created: delta, and the key_epoch.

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

resource "random_pet" "name" {
  for_each = var.habitats
  length   = 2
}
resource "local_file" "habitat" {
  for_each = var.habitats
  filename = "${path.module}/out/habitats/${each.key}.json"
  content = jsonencode({
    name     = random_pet.name[each.key].id
    biome    = each.value.biome
    capacity = each.value.capacity
  })
}

moved {
  from = random_password.key
  to   = random_password.registry_key
}
moved {
  from = random_pet.alpha_name
  to   = random_pet.name["alpha"]
}
moved {
  from = random_pet.beta_name
  to   = random_pet.name["beta"]
}
moved {
  from = random_pet.delta_name
  to   = random_pet.name["delta"]
}
moved {
  from = local_file.alpha
  to   = local_file.habitat["alpha"]
}
moved {
  from = local_file.beta
  to   = local_file.habitat["beta"]
}
removed {
  from = random_pet.gamma_name
  lifecycle {
    destroy = false
  }
}
removed {
  from = local_file.gamma
  lifecycle {
    destroy = false
  }
}
resource "random_password" "registry_key" {
  length  = 24
  special = false
  lifecycle {
    replace_triggered_by = [terraform_data.key_epoch]
  }
}

resource "terraform_data" "key_epoch" {
  input = var.key_epoch
}
