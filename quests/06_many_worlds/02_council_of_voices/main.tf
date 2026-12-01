# ⚔️ Quest 6.2 — The Council of Voices
# 📖 Read: book/src/06_many_worlds/02_council_of_voices.md
#
# This ritual is complete. Its variables get answers from many voices at once:
#   variables.tf (defaults) · terraform.tfvars · 00-base.auto.tfvars ·
#   zz-local.auto.tfvars · prod.tfvars (NOT read automatically) ·
#   TF_VAR_… environment variables · -var on the command line.
#
# Cast it ONCE so that the Memory of the Planet records exactly:
#   world     = "prod"
#   domes     = 9
#   shift     = "dawn"
#   commander = "Noor"
# Change NO file to do it — only the command line (flags and environment).
#
# Then save the outputs for the Order's scripts, in JSON:
#   terraform output -json > out/report.json
#
# Then `just quest`. (The Gatekeepers test what happens WITHOUT any flags.)

terraform {
  required_version = ">= 1.7"
  required_providers {
    terraform = {
      source = "terraform.io/builtin/terraform"
    }
  }
}

# terraform_data stores its input in state: proof of what was cast.
# (The outputs are stored in state too.)
resource "terraform_data" "council" {
  input = {
    world     = var.world
    domes     = var.domes
    shift     = var.shift
    commander = var.commander
  }
}

output "world" {
  value = var.world
}

output "domes" {
  value = var.domes
}

output "shift" {
  value = var.shift
}

output "commander" {
  value = var.commander
}
