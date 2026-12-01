# ⚔️ Quest 7.4 — Mock Familiars
# 📖 Read: book/src/07_gatekeepers_craft/04_mock_familiars.md
#
# This ritual is correct — don't change it. Every morning it reads the
# weather satellite's forecast and the surface thermometer, and posts the
# day's orders:
#
#   forecast is "storm"           → SEAL THE DOMES     (storms beat everything)
#   else, colder than -80 °C      → LIGHT THE HEATERS
#   else                          → ALL CLEAR
#
# The satellite writes its forecast as one word followed by a newline
# ("storm\n"). In a test there is no satellite (satellite/forecast.txt does
# not exist) and the thermometer is random. Your Gatekeepers in
# tests/weather.tftest.hcl must fake both — with mocks and overrides.

terraform {
  required_version = ">= 1.11" # override_during = plan needs 1.11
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

data "local_file" "forecast" {
  filename = "${path.module}/satellite/forecast.txt"
}

resource "random_integer" "temperature" {
  min = -120
  max = 20
}

locals {
  storm = trimspace(data.local_file.forecast.content) == "storm"
  cold  = random_integer.temperature.result <= -80

  orders = local.storm ? "SEAL THE DOMES" : local.cold ? "LIGHT THE HEATERS" : "ALL CLEAR"
}

resource "local_file" "orders" {
  filename = "${path.module}/out/orders.txt"
  content  = "${local.orders}\n"
}

output "temperature" {
  value = random_integer.temperature.result
}

output "orders" {
  value = local.orders
}
