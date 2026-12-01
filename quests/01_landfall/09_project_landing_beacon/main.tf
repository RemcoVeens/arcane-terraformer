# 🏗️ Project 1.9 — The Landing Beacon
# 📖 Read: book/src/01_landfall/09_project_landing_beacon.md
#
# Everything from Chapter 1, in one ritual. Three files:
#   main.tf      — this file: the terraform block and the resources
#   variables.tf — what the caller tells the beacon
#   outputs.tf   — what the beacon echoes back
# The book page has the full specification. The Gatekeepers in tests/ are the
# exact contract. When it passes: `just play 1` to light the beacon for real.

# TODO 1: a terraform block — Terraform >= 1.7, providers local (~> 2.5) and random (~> 3.6)
terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~>2.5"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

# TODO 2: random_pet "callsign" — two words long
resource "random_pet" "callsign" {
  length = 2
}

# TODO 3: local_file "manifest" — out/manifest.json, containing jsonencode() of an object with
#   colony   = the colony's name
#   site     = the whole landing site object
#   callsign = the callsign
#   crew     = the crew list
#   supplies = the supplies map
resource "local_file" "manifest" {
  filename = "${path.module}/out/manifest.json"
  content = jsonencode({
    colony   = var.colony.name
    site     = var.colony.site
    callsign = random_pet.callsign.id
    crew     = var.crew
    supplies = var.supplies
  })
}

# TODO 4: local_file "beacon" — out/beacon.txt, containing exactly (one line, ending in a newline):
#   📡 <colony name> calling the Order. Callsign <callsign>. <number of crew> souls landed at <site name>.
resource "local_file" "beacon" {
  filename = "${path.module}/out/beacon.txt"
  content  = "📡 ${var.colony.name} calling the Order. Callsign ${random_pet.callsign.id}. ${length(var.crew)} souls landed at ${var.colony.site.name}.\n"
}
