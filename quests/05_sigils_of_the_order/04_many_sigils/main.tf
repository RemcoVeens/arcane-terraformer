# ⚔️ Quest 5.4 — A Circle of Sigils
# 📖 Read: book/src/05_sigils_of_the_order/04_many_sigils.md
#
# One sigil, many domes. `for_each` and `count` work on module blocks exactly
# like on resources — and then module.<NAME> becomes a map (or a list) of
# module instances, each with its own outputs.
#
# The sigils in modules/ are complete:
#   modules/dome   — inputs: name, size ("small" or "large"), out_dir
#                    outputs: path, capacity
#   modules/beacon — inputs: message, out_dir
#                    output:  path

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "domes" {
  description = "The domes to build, by name."
  type = map(object({
    size = string
  }))
  default = {
    hearth  = { size = "large" }
    orchard = { size = "small" }
    forge   = { size = "small" }
  }
}

variable "beacon_enabled" {
  description = "Whether to light a beacon."
  type        = bool
  default     = true
}

# TODO 1: module "dome" — ONE instance per entry of var.domes (for_each), with
#   name    = the map key
#   size    = the entry's size
#   out_dir = "${path.module}/out"


# TODO 2: module "beacon" — exactly one instance when var.beacon_enabled is
#   true, none when it is false (count = condition ? 1 : 0), with
#   message = "${length(var.domes)} domes stand"
#   out_dir = "${path.module}/out"


# TODO 3: output "dome_paths" — a map from dome name to that dome's path.
#   module.dome is now a map of instances: use a `for` expression.


# TODO 4: output "total_capacity" — the sum of all domes' capacity.


# TODO 5: output "beacon_path" — the beacon's path, or null when there is no
#   beacon. module.beacon is a LIST of 0 or 1 instances: one(...) is your friend.
