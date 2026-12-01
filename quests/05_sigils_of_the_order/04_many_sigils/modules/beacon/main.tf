# 🔮 The Beacon Sigil. Complete; don't change it.

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "message" {
  description = "What the beacon says."
  type        = string
}

variable "out_dir" {
  description = "Folder to write the beacon file into."
  type        = string
}

resource "local_file" "beacon" {
  filename = "${var.out_dir}/beacon.txt"
  content  = "🔆 ${var.message}\n"
}

output "path" {
  description = "Path of the beacon file."
  value       = local_file.beacon.filename
}
