# 🏛️ The habitat sigil. Correct as it is — the subject of your Gatekeepers.

terraform {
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

variable "name" {
  description = "Habitat name: 3 to 16 characters — lowercase letters, digits, dashes — starting with a letter."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{2,15}$", var.name))
    error_message = "name must be 3-16 lowercase letters, digits or dashes, starting with a letter."
  }
}

variable "crew" {
  description = "The crew. Someone must be the commander."
  type = list(object({
    name = string
    role = string
  }))

  validation {
    condition     = contains([for c in var.crew : c.role], "commander")
    error_message = "Every habitat needs a commander."
  }
}

variable "oxygen_days" {
  description = "Days of oxygen to stock: 1 to 365."
  type        = number

  validation {
    condition     = var.oxygen_days >= 1 && var.oxygen_days <= 365
    error_message = "oxygen_days must be between 1 and 365."
  }
}

resource "random_id" "suffix" {
  byte_length = 2
}

locals {
  id = "${var.name}-${random_id.suffix.hex}"

  # One kg per colonist per day, plus one reserve day.
  oxygen_kg = length(var.crew) * (var.oxygen_days + 1)
}

resource "local_file" "manifest" {
  filename = "${path.root}/out/${local.id}.json"
  content = jsonencode({
    id        = local.id
    crew      = var.crew
    oxygen_kg = local.oxygen_kg
  })
}

output "id" {
  description = "<name>-<4 hex digits>, unique per habitat."
  value       = local.id
}

output "commander" {
  description = "Name of the (first) commander."
  value       = [for c in var.crew : c.name if c.role == "commander"][0]
}

output "roles" {
  description = "Every role in the crew, sorted, each once."
  value       = sort(distinct([for c in var.crew : c.role]))
}

output "oxygen_kg" {
  description = "Oxygen to stock, in kg."
  value       = local.oxygen_kg
}

output "manifest_path" {
  value = local_file.manifest.filename
}

output "manifest" {
  description = "The manifest, as an object."
  value       = jsondecode(local_file.manifest.content)
}
