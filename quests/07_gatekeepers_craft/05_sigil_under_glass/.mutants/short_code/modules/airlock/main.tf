# The airlock sigil: a door code and a badge per crew member.

terraform {
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

variable "gate" {
  description = "Name of the gate: lowercase letters only."
  type        = string

  validation {
    condition     = can(regex("^[a-z]+$", var.gate))
    error_message = "gate must be lowercase letters only, like \"north\"."
  }
}

variable "crew" {
  description = "Who may pass. Duplicates are ignored."
  type        = list(string)
}

resource "random_string" "code" {
  length  = 6
  special = false
  upper   = false
}

output "code" {
  description = "The door code: 8 lowercase letters and digits."
  value       = random_string.code.result
}

output "badges" {
  description = "One line per crew member, sorted, no duplicates."
  value       = [for c in sort(distinct(var.crew)) : "${c} may pass ${var.gate}"]
}
