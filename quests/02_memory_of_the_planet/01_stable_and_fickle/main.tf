# ⚔️ Quest 2.1 — Stable and Fickle
# 📖 Read: book/src/02_memory_of_the_planet/01_stable_and_fickle.md
#
# The outpost gets a random name, chosen once and remembered in state. Good:
# a name that changed on every apply would be useless. But when the outpost
# moves to a new site, it deserves a new name. And the drill rig records its
# depth, but must be torn down and rebuilt whenever the site changes.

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

variable "site" {
  description = "Where the outpost stands."
  type        = string
  default     = "Jezero"
}

variable "motto" {
  description = "Painted on the plaque. Changing it must NOT rename the outpost."
  type        = string
  default     = "Per aspera ad astra"
}

variable "drill_depth" {
  description = "How deep the drill goes, in metres."
  type        = number
  default     = 40
}

# TODO 1: the name must stay the same across applies, EXCEPT when var.site
# changes. Give it `keepers`: a map of values that, when they change, make
# the random provider pick a new name.
resource "random_pet" "outpost" {
  length = 2
  keepers = {
    site = var.site
  }
}

# TODO 2: fill in the drill rig.
#   - its `input` is var.drill_depth (so its `output` echoes the depth)
#   - it must be REPLACED (new id) whenever var.site changes: use triggers_replace
#   A new depth alone is just an update in place: same rig, same id.
resource "terraform_data" "drill" {
  input            = var.drill_depth
  triggers_replace = var.site
}

resource "local_file" "plaque" {
  filename = "${path.module}/out/plaque.txt"
  content  = "Outpost ${random_pet.outpost.id} at ${var.site}: ${var.motto}\n"
}

output "outpost_name" {
  value = random_pet.outpost.id
}

output "drill_id" {
  value = terraform_data.drill.id
}

output "drill_depth" {
  value = terraform_data.drill.output
}
