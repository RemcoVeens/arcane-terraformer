# ⚔️ Quest 5.5 — The Sigil's Familiars
# 📖 Read: book/src/05_sigils_of_the_order/05_sigil_familiars.md
#
# ❌ The outpost sigil (modules/outpost/) was carved in the old days, before
# Terraform 0.13, and the Engine refuses to multiply it. This root file is
# fine — fix the SIGIL:
#
#   TODO 1: a child module must not CONFIGURE providers. Remove the provider
#           block from modules/outpost/main.tf.
#   TODO 2: a child module must still DECLARE which providers it needs, and
#           which versions it works with: give modules/outpost a terraform
#           block with required_providers for `local` (~> 2.5) and
#           `random` (~> 3.6), and required_version >= 1.7.
#
# The Oracle checks TODO 2 with `terraform providers` — run it yourself and
# look at the tree it draws.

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

# The ROOT module is where providers are configured. Neither of ours needs
# settings, so these blocks are empty (and optional) — but this is where e.g.
# `provider "aws" { region = "eu-west-1" }` would live.
provider "local" {}
provider "random" {}

module "outpost" {
  source   = "./modules/outpost"
  for_each = toset(["phobos", "deimos"])

  moon    = each.key
  out_dir = "${path.module}/out"
}

output "outposts" {
  value = { for moon, o in module.outpost : moon => o.callsign }
}
