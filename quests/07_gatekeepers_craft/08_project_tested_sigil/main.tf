# 🏗️ Project 7.8 — A Tested Sigil
# 📖 Read: book/src/07_gatekeepers_craft/08_project_tested_sigil.md
#
# The habitat sigil (modules/habitat) is finished, and correct. The Order
# will hand it to every colony on Mars — but only with a full suite of
# Gatekeepers. Write it in tests/sigil.tftest.hcl.
#
# This root ritual only calls the sigil once, for `just play 7`.
# Don't change any .tf file: the Oracle compares against them.

terraform {
  required_version = ">= 1.11"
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

variable "name" {
  description = "Habitat name."
  type        = string
  default     = "ares-prime"
}

variable "crew" {
  description = "The crew of the habitat."
  type = list(object({
    name = string
    role = string
  }))
  default = [{ name = "ilya", role = "commander" }]
}

variable "oxygen_days" {
  description = "Days of oxygen to stock."
  type        = number
  default     = 30
}

module "habitat" {
  source = "./modules/habitat"

  name        = var.name
  crew        = var.crew
  oxygen_days = var.oxygen_days
}

output "id" {
  value = module.habitat.id
}

output "commander" {
  value = module.habitat.commander
}

output "roles" {
  value = module.habitat.roles
}

output "oxygen_kg" {
  value = module.habitat.oxygen_kg
}

output "manifest_path" {
  value = module.habitat.manifest_path
}

output "manifest" {
  value = module.habitat.manifest
}
