# ⚔️ Quest 5.6 — Where Sigils Come From
# 📖 Read: book/src/05_sigils_of_the_order/06_sigil_origins.md
#
# ❌ A visiting mage from the Registry wrote these module calls, and
# `terraform init` refuses them. Both sigils DO exist, in ./modules/.
#
#   TODO 1: fix the source of module "relay" — init tells you how.
#   TODO 2: fix module "vault" — a sigil from a local folder has no version
#           number: its version is simply whatever is in the folder.
#   TODO 3: in catalog.tf, write down three addresses for the Order's archive.

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

module "relay" {
  source  = "modules/relay"
  out_dir = "${path.module}/out"
}

module "vault" {
  source  = "./modules/vault"
  version = "1.2.0"
  out_dir = "${path.module}/out"
}

output "files" {
  value = [module.relay.path, module.vault.path]
}
