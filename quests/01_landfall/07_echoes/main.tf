# ⚔️ Quest 1.7 — Echoes
# 📖 Read: book/src/01_landfall/07_echoes.md
#
# The ritual conjures a weather report and an airlock code. Nobody can see
# them unless the ritual echoes them back. Add the outputs.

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

resource "random_integer" "temperature" {
  min = -120
  max = 20
}

resource "random_password" "airlock" {
  length  = 16
  special = false
}

resource "local_file" "weather" {
  filename = "${path.module}/out/weather.txt"
  content  = "Surface temperature: ${random_integer.temperature.result} °C\n"
}

# TODO 1: output `report_path`   — the filename of local_file.weather
output "report_path" {
  value = local_file.weather.filename
}
# TODO 2: output `report_sha256` — the content_sha256 attribute of local_file.weather
#                                   (it is only known after apply — look at the plan!)
output "report_sha256" {
  value = local_file.weather.content_sha256
}
# TODO 3: output `temperature`   — the result of random_integer.temperature,
#                                   with description "Surface temperature in °C"
output "temperature" {
  description = "Surface temperature in °C"
  value       = random_integer.temperature.result
}
# TODO 4: output `airlock_code`  — the result of random_password.airlock
#                                   (the Engine will refuse at first. Read why.)
output "airlock_code" {
  value     = random_password.airlock.result
  sensitive = true
}
