# ⚔️ Quest 2.0 — What the Planet Remembers
# 📖 Read: book/src/02_memory_of_the_planet/00_what_the_planet_remembers.md
#
# This ritual is complete. This quest is about *reading* the Memory of the Planet.
# Inside this folder:
#
#   1. terraform init && terraform apply      — cast it, so the planet remembers something
#   2. terraform state list                   — every address in the memory
#   3. terraform state show <address>         — one resource, every attribute
#   4. terraform show -json | jq              — the whole memory, as data
#
# Then create a file `memory.txt` in this folder with exactly these four lines,
# filled in with what YOUR planet remembers (no quotes needed):
#
#   resources      = <how many resources the planet remembers>
#   seed_hex       = <the `hex` attribute of random_id.seed>
#   charter_sha256 = <the `content_sha256` attribute of local_file.charter>
#   vault_password = <the `result` of random_password.vault>
#
# The last one is hidden by `state show`. It is NOT hidden in the state itself.
# That is the lesson. Then `just quest`.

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

resource "random_pet" "colony" {
  length = 2
}

resource "random_id" "seed" {
  byte_length = 8
}

resource "random_password" "vault" {
  length  = 20
  special = false
}

resource "local_file" "charter" {
  filename = "${path.module}/out/charter.txt"
  content  = "Colony ${random_pet.colony.id}, founded on seed ${random_id.seed.hex}.\n"
}
