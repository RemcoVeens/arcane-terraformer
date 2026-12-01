# 🔮 The Habitat Sigil — a child module. It is complete: read it, don't change it.
#
# A module is just a folder of .tf files. This one has:
#   inputs  (variable blocks)  — what the caller must tell it
#   a resource                 — what it builds
#   outputs (output blocks)    — what it tells the caller back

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

variable "out_dir" {
  description = "Folder to write the habitat file into."
  type        = string
}

resource "local_file" "habitat" {
  filename = "${var.out_dir}/${var.name}.habitat"
  content  = "🏠 Habitat ${var.name}: sealed and pressurised.\n"
}

output "path" {
  description = "Path of the habitat file."
  value       = local_file.habitat.filename
}
