# ⚔️ Quest 7.3 — What the Scrying Cannot See
# 📖 Read: book/src/07_gatekeepers_craft/03_plan_or_apply.md
#
# This ritual is correct — don't change it.
#
# ❌ A junior Gatekeeper wrote tests/beacon.tftest.hcl. Every assert in it
# states something TRUE about this ritual — and still the tests break,
# because some runs ask the scrying (plan) about things that only exist
# after the casting (apply).
#
# Fix the test file:
#   - keep every assert (the Oracle counts them, and runs them against
#     buggy copies of this ritual);
#   - keep the run names;
#   - keep `command = plan` wherever a plan CAN answer — at least two runs.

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

variable "station" {
  description = "The station that owns the beacon."
  type        = string
  default     = "olympus"
}

variable "band" {
  description = "Radio band, 0 to 9. Each band is 25 MHz above the last, starting at 400 MHz."
  type        = number
  default     = 3
}

resource "random_id" "beacon" {
  byte_length = 4
  keepers = {
    band = var.band
  }
}

locals {
  frequency_mhz = 400 + var.band * 25
  callsign      = "${upper(var.station)}-${random_id.beacon.hex}"
}

resource "local_file" "beacon" {
  filename = "${path.module}/out/beacon-${var.station}.txt"
  content  = "${local.callsign} broadcasting on ${local.frequency_mhz} MHz\n"
}

output "frequency_mhz" {
  value = local.frequency_mhz
}

output "callsign" {
  value = local.callsign
}

output "beacon_path" {
  value = local_file.beacon.filename
}

output "beacon" {
  value = local_file.beacon.content
}
