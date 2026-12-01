# 🛰️ The orbital stack — owned by the Order's Orbital Guild, not by you.
# It is complete. Cast it FIRST, from inside this folder:
#   cd orbital && terraform init && terraform apply
# Its outputs are its public promise to every colony that reads its memory.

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
  value = {
    dev  = "D-7"
    prod = "P-1"
  }
}
