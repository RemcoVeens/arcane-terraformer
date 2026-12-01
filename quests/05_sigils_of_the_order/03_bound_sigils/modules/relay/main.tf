# 🔮 The Relay Sigil — broadcasts messages to the Order. Complete; don't change it.

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "messages" {
  description = "Lines to broadcast."
  type        = list(string)
}

variable "out_dir" {
  description = "Folder to write the relay log into."
  type        = string
}

resource "local_file" "relay" {
  filename = "${var.out_dir}/relay.log"
  content  = join("", [for m in var.messages : "📡 ${m}\n"])
}

output "path" {
  description = "Path of the relay log."
  value       = local_file.relay.filename
}
