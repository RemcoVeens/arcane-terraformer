# ⚔️ Quest 3.3 — Forks in the Dust
# 📖 Read: book/src/03_runes_of_expression/03_forks_in_the_dust.md
#
# When a dust storm rises, the colony's orders change. Teach the ritual to
# choose — and to *leave things out* when there's nothing to say.
#
# ❌ First, the Engine refuses this ritual. Run `terraform validate` and read
#    why. That's TODO 1.

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "storm_level" {
  description = "0 = clear skies … 5 = the sky is gone."
  type        = number
}

variable "restricted" {
  description = "Should only the colony's mages be able to read the orders?"
  type        = bool
  default     = false
}

variable "operator" {
  description = "Who signs the orders. Nobody in particular, if left out."
  type        = string
  default     = null
}

locals {
  # TODO 2: "seal the domes" when storm_level is 3 or more, "carry on" otherwise
  orders = var.storm_level >= 3 ? "seal the domes" : "carry on"

  # TODO 3: the operator's name — or "the Order" when no operator was given
  signature = var.operator != null ? var.operator : "the Order"
}

resource "local_file" "orders" {
  filename        = "${path.module}/out/orders.txt"
  content         = "Storm level ${var.storm_level}: ${local.orders}.\nSigned, ${local.signature}.\n"
  file_permission = var.restricted ? "0600" : null

  # TODO 4: when var.restricted is true, file_permission must be "0600".
  #   Otherwise, don't set it at all — leave it to the provider's default.
  #   (One argument, one conditional expression. No copy of the resource!)
}

# TODO 1: fix this output. In a storm it lists the actions to take; in calm
#   weather it should be an EMPTY LIST, not the string "none".
output "actions" {
  value = var.storm_level >= 3 ? ["seal the domes", "ground the rovers"] : []
}
