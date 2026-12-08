# ⚔️ Quest 4.8 — Oaths and Omens
# 📖 Read: book/src/04_multiplying_sigil/08_oaths_and_omens.md
#
# The dome's oxygen plant. How much it really produces is only known once it
# is built (random_integer plays the plant). Swear three things about it:
#
#   an OATH BEFORE   (precondition)  — refuse to even plan a plant for too many colonists
#   an OATH AFTER    (postcondition) — once built, the plant must cover the colony's need
#   an OMEN          (check block)   — warn, but don't stop, when the margin is thin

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

variable "colonists" {
  description = "Souls breathing in this dome."
  type        = number
  default     = 40
}

locals {
  oxygen_need = var.colonists * 0.84 # kg of O₂ per day
}

# The plant. Its output is only known after it is built.
# (keepers: a different number of colonists means a new plant.)
resource "random_integer" "oxygen_output" {
  min = 20
  max = 100
  keepers = {
    colonists = var.colonists
  }

  lifecycle {
    # TODO 2: a postcondition: the plant's result (use `self`) must be at least
    #         local.oxygen_need. Say both numbers in the error_message.
    postcondition {
      condition     = self.result >= local.oxygen_need
      error_message = "The plant produces ${self.result} kg/day, but the colony needs ${local.oxygen_need}."
    }
  }
}

resource "local_file" "plant" {
  filename = "${path.module}/out/oxygen-plant.txt"
  content  = "Oxygen plant: ${random_integer.oxygen_output.result} kg/day for ${var.colonists} colonists\n"

  lifecycle {
    # TODO 1: a precondition: the plant is rated for at most 60 colonists.
    precondition {
      condition     = var.colonists < 60
      error_message = "the plant is rated for at most 60 colonists"
    }
  }
}

# TODO 3: a check block named `oxygen_margin` with an assert: the output should
#         be at least 1.5 × local.oxygen_need. When it isn't, the Engine must
#         WARN and carry on — a thin margin is an omen, not a disaster.
check "oxygen_margin" {
  assert {
    condition     = local.oxygen_need * 1.5 <= random_integer.oxygen_output.result
    error_message = "${random_integer.oxygen_output.result} is less then ${1.5 * local.oxygen_need}"
  }

}
