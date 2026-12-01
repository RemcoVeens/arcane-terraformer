# ⚔️ Quest 7.5 — The Sigil Under Glass
# 📖 Read: book/src/07_gatekeepers_craft/05_sigil_under_glass.md
#
# This ritual and its module are correct — don't change them.
#
# The `airlock` sigil (modules/airlock) hands out a door code and one badge
# line per crew member. The root ritual uses it for the north gate and writes
# a roster file.
#
# Test BOTH layers in tests/airlock.tftest.hcl:
#   - the module on its own, under glass:   run "..." { module { source = "./modules/airlock" } }
#   - the root, with the module replaced by a fake: override_module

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

variable "crew" {
  description = "Who may pass the north gate."
  type        = list(string)
  default     = ["noor", "ilya"]
}

module "north" {
  source = "./modules/airlock"

  gate = "north"
  crew = var.crew
}

resource "local_file" "roster" {
  filename = "${path.module}/out/roster.txt"
  content  = "${join("\n", module.north.badges)}\nCode: ${module.north.code}\n"
}

output "roster" {
  value = local_file.roster.content
}
