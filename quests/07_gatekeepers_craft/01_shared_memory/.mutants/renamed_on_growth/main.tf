# ⚔️ Quest 7.1 — Many Runs, One Memory
# 📖 Read: book/src/07_gatekeepers_craft/01_shared_memory.md
#
# This ritual is correct — don't change it. It names a new colony and keeps
# a registry file for it. Write the Gatekeepers in tests/registry.tftest.hcl.
#
# What a good test must pin down:
#   - the colony's name has two words, and it NEVER changes once given,
#     not even when the colony grows (people paint names on domes);
#   - the registry says "Colony <name>: <n> settlers" — and "1 settler"
#     for a colony of one.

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

variable "settlers" {
  description = "How many settlers live in the colony."
  type        = number
  default     = 3
}

resource "random_pet" "colony" {
  length = 2
  keepers = {
    settlers = var.settlers
  }
}

resource "local_file" "registry" {
  filename = "${path.module}/out/registry.txt"
  content  = "Colony ${random_pet.colony.id}: ${var.settlers} ${var.settlers == 1 ? "settler" : "settlers"}\n"
}

output "name" {
  value = random_pet.colony.id
}

output "registry" {
  value = local_file.registry.content
}
