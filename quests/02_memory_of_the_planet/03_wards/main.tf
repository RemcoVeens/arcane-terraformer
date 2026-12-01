# ⚔️ Quest 2.3 — Wards
# 📖 Read: book/src/02_memory_of_the_planet/03_wards.md
#
# Two wards to weave with `lifecycle` blocks.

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

variable "governor" {
  description = "The colony's current governor."
  type        = string
  default     = "Ilya"
}

variable "reactor_model" {
  description = "The reactor model. Swapping it must rotate the reactor's access key."
  type        = string
  default     = "mk1"
}

# The founding stone is carved ONCE, with the name of the first governor.
# Governors come and go, but nobody re-carves the founding stone.
#
# TODO 1: add a lifecycle block so that later changes to `content` are
# ignored. (Without it, a new governor would make the Engine destroy and
# re-create the stone: every argument of local_file forces replacement.)
resource "local_file" "founding_stone" {
  filename = "${path.module}/out/founding_stone.txt"
  content  = "Founded under governor ${var.governor}.\n"
  lifecycle {
    ignore_changes = [content]
  }
}

resource "terraform_data" "reactor" {
  input = var.reactor_model
}

# TODO 2: whenever the reactor changes, this key must be regenerated.
# Nothing in the key's arguments refers to the reactor, so add a lifecycle
# block with replace_triggered_by pointing at terraform_data.reactor.
resource "random_id" "reactor_key" {
  byte_length = 8
  lifecycle {
    replace_triggered_by = [terraform_data.reactor]
  }
}

output "stone" {
  value = local_file.founding_stone.content
}

output "reactor_key" {
  value = random_id.reactor_key.hex
}
