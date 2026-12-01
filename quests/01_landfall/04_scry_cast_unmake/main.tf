# ⚔️ Quest 1.4 — Scry, Cast, Unmake
# 📖 Read: book/src/01_landfall/04_scry_cast_unmake.md
#
# This ritual is already complete. This quest is about *you* driving the Engine.
# Inside this folder, on the command line:
#
#   1. terraform init                          — summon the providers
#   2. terraform plan                          — scry: what would happen?
#   3. terraform plan -out=landing.tfplan      — scry, and keep the vision
#   4. terraform apply landing.tfplan          — cast exactly that vision
#   5. terraform state list / terraform show   — what does the planet remember?
#   6. terraform plan                          — scry again: "No changes."
#
# Then `just quest`. (Afterwards, try `terraform destroy` — and apply again.)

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

resource "random_pet" "expedition" {
  length = 3
}

resource "local_file" "flag" {
  filename = "${path.module}/out/flag.txt"
  content  = "🚩 Planted by expedition ${random_pet.expedition.id}\n"
}

output "expedition" {
  value = random_pet.expedition.id
}
