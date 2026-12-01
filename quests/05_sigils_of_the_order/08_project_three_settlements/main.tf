# 🏗️ Project 5.8 — Three Settlements
# 📖 Read: book/src/05_sigils_of_the_order/08_project_three_settlements.md
#
# The Order's decree: every settlement is built from the SAME sigil.
#   modules/settlement/ — the sigil you carve (variables.tf, main.tf, outputs.tf)
#   this folder         — the root that calls it once per settlement
# The book page has the full specification; the Gatekeepers in tests/ are the
# exact contract. When it passes: `just play 5` to found them for real.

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

# TODO 4: module "settlement" — one instance per entry of var.settlements, with
#   key        = the map key
#   population = the entry's population
#   domes      = the entry's domes
#   out_dir    = "${path.module}/out"
