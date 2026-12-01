# ⚔️ Quest 5.1 — The Sigil Speaks
# 📖 Read: book/src/05_sigils_of_the_order/01_sigil_speaks.md
#
# This root module is DONE. It calls the greenhouse sigil twice: once with
# every input answered, once with only the inputs that have no sensible default.
#
# Your work is inside the sigil: modules/greenhouse/variables.tf and
# modules/greenhouse/outputs.tf. modules/greenhouse/main.tf is done — read it
# to see which var.* it uses and which values it computes.

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

module "eden" {
  source = "./modules/greenhouse"

  name    = "Eden"
  crops   = ["potato", "algae"]
  area_m2 = 200
  out_dir = "${path.module}/out"
}

module "sprout" {
  source = "./modules/greenhouse"

  name    = "Sprout"
  out_dir = "${path.module}/out"
}

output "eden_yield" {
  value = module.eden.daily_yield_kg
}

output "sprout_yield" {
  value = module.sprout.daily_yield_kg
}

output "greenhouse_paths" {
  value = [module.eden.path, module.sprout.path]
}
