# 🔮 The Habitat Sigil — builds on a surveyed site. Complete; don't change it.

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
  description = "Name of the habitat."
  type        = string
}

variable "site" {
  description = "Where to build: the kind of object the survey sigil returns."
  type = object({
    name      = string
    latitude  = number
    longitude = number
  })
}

variable "out_dir" {
  description = "Folder to write the habitat file into."
  type        = string
}

locals {
  address = "${var.name} @ ${var.site.name} (${var.site.latitude}, ${var.site.longitude})"
}

resource "local_file" "habitat" {
  filename = "${var.out_dir}/${lower(var.name)}.habitat"
  content  = "🏠 ${local.address}\n"
}

output "address" {
  description = "Name and location of the habitat."
  value       = local.address
}
