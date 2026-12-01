# 🛰️ The orbital stack — shared by every colony, owned by the Orbital Guild.
# It is complete. Cast it FIRST (once — it is the same for dev and prod):
#   cd orbital && terraform init && terraform apply

terraform {
  required_version = ">= 1.7"
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

resource "random_pet" "station" {
  prefix = "station"
  length = 1
}

output "station_name" {
  value = random_pet.station.id
}

output "relay_frequency_mhz" {
  value = 1420
}

output "docking_ports" {
  description = "One docking port per world."
  value = {
    dev  = "D-7"
    prod = "P-1"
  }
}
