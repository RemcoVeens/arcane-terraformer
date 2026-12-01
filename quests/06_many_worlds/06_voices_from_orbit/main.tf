# ⚔️ Quest 6.6 — Voices from Orbit
# 📖 Read: book/src/06_many_worlds/06_voices_from_orbit.md
#
# Two stacks, two memories:
#   orbital/  — the Orbital Guild's stack (complete). It has its OWN state:
#               orbital/terraform.tfstate, after you cast it.
#   .         — your colony's uplink (this folder). It must read the orbital
#               stack's OUTPUTS from that state, without owning anything of it.
#
#   1. cd orbital && terraform init && terraform apply && cd ..
#   2. Fill in the TODOs below.
#   3. just quest

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
    terraform = {
      source = "terraform.io/builtin/terraform"
    }
  }
}

# TODO 1: a data source `terraform_remote_state` named `orbital`
#   - backend = "local"
#   - config  = { path = "<this module's folder>/orbital/terraform.tfstate" }


# TODO 2: a local_file `uplink` → out/uplink.txt with exactly (one line + newline):
#   Uplink to <station_name> on <relay_frequency_mhz> MHz, docking at <the dev docking port>.


output "station" {
  # TODO 3: the orbital stack's station_name
  value = "TODO"
}

output "frequency" {
  # TODO 4: the orbital stack's relay_frequency_mhz
  value = 0
}
