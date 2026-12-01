# 🔮 The Airlock Sigil. This file is fine — the trouble is in its inputs and outputs.

terraform {
  required_version = ">= 1.7"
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

resource "random_password" "code" {
  length  = 8
  special = false
}

resource "local_file" "door" {
  filename = "${var.out_dir}/airlock-${var.name}.txt"
  content  = "🚪 Airlock ${var.name}: cycles in ${var.cycle_seconds} s.\n"
}
