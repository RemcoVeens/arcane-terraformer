# 🔮 The Relay Sigil. Complete; don't change it.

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
  description = "Folder to write the relay file into."
  type        = string
}

resource "local_file" "relay" {
  filename = "${var.out_dir}/relay.txt"
  content  = "📡 Relay online.\n"
}

output "path" {
  description = "Path of the relay file."
  value       = local_file.relay.filename
}
