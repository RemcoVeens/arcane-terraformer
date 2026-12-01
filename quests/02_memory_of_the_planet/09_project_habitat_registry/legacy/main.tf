# 📜 The LEGACY Habitat Registry (v1) — what is live on the planet today. Don't edit me.
#
# The Oracle casts this into a scratch planet, then scries YOUR main.tf
# against that memory. The refactor must destroy nothing.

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
