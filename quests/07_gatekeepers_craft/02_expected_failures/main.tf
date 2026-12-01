# ⚔️ Quest 7.2 — Welcome Failures
# 📖 Read: book/src/07_gatekeepers_craft/02_expected_failures.md
#
# This ritual is correct — don't change it. It guards itself with four
# conditions. A Gatekeeper must prove each guard REFUSES what it should refuse,
# and ACCEPTS what it should accept, right at the edges.
# Write them in tests/failures.tftest.hcl.

terraform {
  required_version = ">= 1.7"
}

variable "dome_name" {
  description = "Name painted on the dome: lowercase letters, digits and dashes, starting with a letter."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]*$", var.dome_name))
    error_message = "dome_name must be lowercase letters, digits and dashes, starting with a letter."
  }
}

variable "crew_size" {
  description = "Colonists living under the dome: 1 to 12."
  type        = number

  validation {
    condition     = var.crew_size >= 1 && var.crew_size <= 12
    error_message = "A dome holds 1 to 12 colonists."
  }
}

variable "oxygen_tanks" {
  description = "Oxygen tanks installed. One tank keeps three colonists alive."
  type        = number
  default     = 2
}

variable "shield_mm" {
  description = "Thickness of the radiation shield, in mm."
  type        = number
  default     = 25
}

resource "terraform_data" "dome" {
  input = {
    name = var.dome_name
    crew = var.crew_size
  }

  lifecycle {
    precondition {
      condition     = var.oxygen_tanks * 3 >= var.crew_size
      error_message = "${var.oxygen_tanks} tanks cannot keep ${var.crew_size} colonists alive."
    }
  }
}

# A check never blocks the ritual: when it fails, the Engine only warns.
check "radiation" {
  assert {
    condition     = var.shield_mm >= 20
    error_message = "A ${var.shield_mm} mm shield is thinner than the 20 mm the Order recommends."
  }
}

output "dome" {
  value = "${var.dome_name} (${var.crew_size} crew)"
}
