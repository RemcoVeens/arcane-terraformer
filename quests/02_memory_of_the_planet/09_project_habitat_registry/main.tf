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

resource "random_pet" "alpha_name" {
  length = 2
}

resource "random_pet" "beta_name" {
  length = 2
}

resource "random_pet" "gamma_name" {
  length = 2
}

resource "local_file" "alpha" {
  filename = "${path.module}/out/habitats/alpha.json"
  content = jsonencode({
    name     = random_pet.alpha_name.id
    biome    = "greenhouse"
    capacity = 12
  })
}

resource "local_file" "beta" {
  filename = "${path.module}/out/habitats/beta.json"
  content = jsonencode({
    name     = random_pet.beta_name.id
    biome    = "workshop"
    capacity = 8
  })
}

resource "local_file" "gamma" {
  filename = "${path.module}/out/habitats/gamma.json"
  content = jsonencode({
    name     = random_pet.gamma_name.id
    biome    = "quarry"
    capacity = 4
  })
}

resource "random_password" "key" {
  length  = 24
  special = false
}
