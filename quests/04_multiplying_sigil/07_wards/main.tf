# ⚔️ Quest 4.7 — Wards on the Gate
# 📖 Read: book/src/04_multiplying_sigil/07_wards.md
#
# A type says "this is a number". A ward says "this is a SENSIBLE number".
# Guard every input of this ritual, so a bad value is refused at the gate —
# with a clear message — instead of half-way through a cast.
# Only the variable blocks need work; the resources are done.

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "dome_name" {
  description = "Name of the dome."
  type        = string
  # TODO 1: a validation block. A dome name is 3 to 20 characters: lowercase
  #         letters, digits and dashes, starting with a letter.
  #         e.g. "tharsis-2" ✓   "Tharsis" ✗   "th" ✗   "2-tharsis" ✗
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,19}$", var.dome_name))
    error_message = "A dome name is 3 to 20 characters: lowercase letters, digits and dashes, starting with a letter."
  }
}

variable "capacity" {
  description = "How many souls the dome holds."
  type        = number
  # TODO 2: a validation block: a WHOLE number from 1 to 500.
  #         (12.5 souls is not a thing.)
  validation {
    condition     = can(regex("^[0-9-]{1,3}", var.capacity))
    error_message = "must be number"
  }
  validation {
    condition     = 1 <= var.capacity && var.capacity <= 500
    error_message = "need betweend 1 and 500"
  }
  validation {
    condition     = floor(var.capacity) == var.capacity
    error_message = "whole only"
  }
}

variable "airlock_code" {
  description = "The code that opens the airlock."
  type        = string
  # TODO 3: keep it out of plans and logs (sensitive),
  #         and refuse codes shorter than 8 characters.
  sensitive = true
  validation {
    condition     = length(var.airlock_code) >= 8
    error_message = "airlock code needs to be more then 8"
  }
}

variable "tags" {
  description = "Extra tags for the dome."
  type        = map(string)
  default     = {}
  # TODO 4: a caller who passes `tags = null` should get the default {},
  #         not null. (Try it before you fix it: the charter breaks.)
  nullable = false
}

resource "local_file" "charter" {
  filename = "${path.module}/out/charter.txt"
  content  = "Dome ${var.dome_name} holds ${var.capacity} souls. Tags: ${join(",", sort(keys(var.tags)))}\n"
}

resource "local_sensitive_file" "airlock" {
  filename = "${path.module}/out/airlock.code"
  content  = var.airlock_code
}
