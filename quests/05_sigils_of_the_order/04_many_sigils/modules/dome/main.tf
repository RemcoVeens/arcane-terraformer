# 🔮 The Dome Sigil. Complete; don't change it.

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "name" {
  description = "Name of the dome."
  type        = string
}

variable "size" {
  description = "\"small\" (20 souls) or \"large\" (80 souls)."
  type        = string
  default     = "small"

  validation {
    condition     = contains(["small", "large"], var.size)
    error_message = "size must be \"small\" or \"large\"."
  }
}

variable "out_dir" {
  description = "Folder to write the dome file into."
  type        = string
}

locals {
  capacity = var.size == "large" ? 80 : 20
}

resource "local_file" "dome" {
  filename = "${var.out_dir}/dome-${var.name}.txt"
  content  = "⛺ Dome ${var.name} (${var.size}): room for ${local.capacity}.\n"
}

output "path" {
  description = "Path of the dome file."
  value       = local_file.dome.filename
}

output "capacity" {
  description = "How many souls the dome holds."
  value       = local.capacity
}
