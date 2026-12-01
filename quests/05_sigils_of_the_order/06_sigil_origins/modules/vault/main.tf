# 🔮 The Vault Sigil. Complete; don't change it.

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "out_dir" {
  description = "Folder to write the vault file into."
  type        = string
}

resource "local_file" "vault" {
  filename = "${var.out_dir}/vault.txt"
  content  = "🔐 Vault sealed.\n"
}

output "path" {
  description = "Path of the vault file."
  value       = local_file.vault.filename
}
