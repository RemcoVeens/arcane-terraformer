# ⚔️ Quest 7.7 — The Watchtower
# 📖 Read: book/src/07_gatekeepers_craft/07_watchtower.md
#
# This ritual and its Gatekeepers (tests/) are correct — don't change them.
#
# Your work is ci.sh: the pipeline the Watchtower runs on every change anyone
# makes to this ritual, before it may be cast. Open it and follow the TODOs.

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

variable "colony" {
  description = "Colony name: lowercase letters and dashes."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z-]*$", var.colony))
    error_message = "colony must be lowercase letters and dashes."
  }
}

variable "domes" {
  description = "Number of domes, 1 to 20."
  type        = number
  default     = 1

  validation {
    condition     = var.domes >= 1 && var.domes <= 20
    error_message = "A colony has 1 to 20 domes."
  }
}

resource "random_pet" "mayor" {
  length = 2
}

locals {
  domes_label = var.domes == 1 ? "1 dome" : "${var.domes} domes"
}

resource "local_file" "charter" {
  filename = "${path.module}/out/charter.txt"
  content  = "Charter of ${var.colony}: ${local.domes_label}, mayor ${random_pet.mayor.id}.\n"
}

output "domes_label" {
  value = local.domes_label
}

output "charter" {
  value = local_file.charter.content
}
