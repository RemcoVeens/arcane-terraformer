# 🔮 The Greenhouse Sigil. This file is done — the inputs and outputs are yours.

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

locals {
  # half a kilo of food per square metre per crop, per sol
  daily_yield_kg = var.area_m2 * length(var.crops) * 0.5
}

resource "local_file" "greenhouse" {
  filename = "${var.out_dir}/${lower(var.name)}.greenhouse"
  content  = "🌱 ${var.name}: ${var.area_m2} m² of ${join(", ", var.crops)}\n"
}
