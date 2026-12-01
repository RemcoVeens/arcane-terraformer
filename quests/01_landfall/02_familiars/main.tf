# ⚔️ Quest 1.2 — Summoning the Familiars
# 📖 Read: book/src/01_landfall/02_familiars.md
#
# The resources below need two providers: `local` (files) and `random`.
# Terraform *can* guess where to fetch them from, but a Terraformer never
# lets the Engine guess.
#
# TODO: add a `terraform` block at the top of this file that
#   - requires Terraform version >= 1.7
#   - requires the provider `local`  from source "hashicorp/local",  version "~> 2.5"
#   - requires the provider `random` from source "hashicorp/random", version "~> 3.6"
#
# After `just quest` passes, open `.terraform.lock.hcl` and look at what it recorded.

terraform {
  required_version = ">=1.7"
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

resource "random_pet" "rover" {
}

resource "local_file" "registration" {
  filename = "${path.module}/out/rover.txt"
  content  = "Rover ${random_pet.rover.id} reporting for duty.\n"
}
