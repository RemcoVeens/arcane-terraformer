# ⚔️ Quest 4.2 — Domes with Names
# 📖 Read: book/src/04_multiplying_sigil/02_named_domes.md
#
# Habitat 0, habitat 1, habitat 2... Mages give things NAMES. Raise one dome
# per entry of a map, and one beacon per hill of a list.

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
  description = "Capacity of each dome, by dome name."
  type        = map(number)
  default = {
    olympus = 120
    tharsis = 80
    utopia  = 40
  }
}

variable "beacon_hills" {
  description = "Hills that get a beacon. Scouts wrote some hills down twice."
  type        = list(string)
  default     = ["arsia", "pavonis", "arsia"]
}

# TODO 1: `local_file` "dome" — one per entry of var.domes (for_each)
#   filename = "${path.module}/out/dome-<name>.txt"
#   content  = "<name>: room for <capacity> souls\n"     e.g. "tharsis: room for 80 souls\n"


# TODO 2: `local_file` "beacon" — one per hill in var.beacon_hills.
#   for_each will refuse a list: make it a set first (duplicates vanish).
#   filename = "${path.module}/out/beacon-<hill>.txt"
#   content  = "Beacon on <hill>\n"


# TODO 3: output `olympus_file` — the filename of the dome named olympus.


# TODO 4: output `dome_names` — the names of all domes, as a list.
#   (A resource with for_each is a map. Which function gives a map's keys?)
