# ⚔️ Quest 1.8 — The Order of the Glyphs
# 📖 Read: book/src/01_landfall/08_order_of_glyphs.md
#
# ❌ A tired Terraformer wrote this at 3 a.m. Sol-time. It is messy and broken.
#   1. Run `terraform fmt` in this folder and look at what changed.
#   2. Run `terraform validate` and fix what it complains about (two mistakes).
# Don't rewrite the ritual — only fix what the Engine points at.

terraform {
required_version = ">= 1.7"
    required_providers {
  local = {
   source = "hashicorp/local"
          version = "~> 2.5"
        }
  }
}

resource "local_file" "beacon" {
     filename = "${path.module}/out/beacon.txt"
  contnet = "beep... beep... beep...\n"
}

output "beacon_file" {
value = local_file.beacon.file_name
}
