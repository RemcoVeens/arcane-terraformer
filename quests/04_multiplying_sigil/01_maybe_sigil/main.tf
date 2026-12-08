# ⚔️ Quest 4.1 — The Maybe-Sigil
# 📖 Read: book/src/04_multiplying_sigil/01_maybe_sigil.md
#
# Dust storms only come in storm season. The storm shield should exist then,
# and NOT exist the rest of the year.
#
# ❌ A hasty apprentice wrote this. `terraform validate` already refuses it.

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "storm_season" {
  description = "Is it dust storm season?"
  type        = bool
  default     = false
}

resource "local_file" "storm_shield" {
  # TODO 1: count wants a NUMBER of copies. Turn the bool into 1 or 0.
  count = var.storm_season ? 1 : 0

  filename = "${path.module}/out/storm-shield.txt"
  content  = "The storm shield hums.\n"
}

resource "local_file" "dome" {
  filename = "${path.module}/out/dome.txt"
  # TODO 2: replace TODO with the shield's filename when there is a shield,
  #         and with the word none when there isn't.
  content = "Dome Alpha. Shield: ${var.storm_season ? local_file.storm_shield[0].filename : "none"}\n"
}

output "shield_path" {
  # TODO 3: the shield's filename, or null when there is no shield.
  #         Look up the one() function.
  value = one(local_file.storm_shield[*].filename)
}
