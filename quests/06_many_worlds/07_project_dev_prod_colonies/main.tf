# 🏗️ Project 6.7 — Dev & Prod Colonies
# 📖 Read: book/src/06_many_worlds/07_project_dev_prod_colonies.md
#
# One ritual, two worlds. The test colony (dev) and the real one (prod) share
# every line of this ritual but never a memory:
#   - what DIFFERS between them lives in dev.tfvars and prod.tfvars (you write them)
#   - their MEMORIES live in two workspaces, dev and prod
#   - both read the shared orbital stack (orbital/) through its state
# The book page has the full specification; the Gatekeepers are the contract.
# Files: main.tf (this), variables.tf, outputs.tf, dev.tfvars, prod.tfvars.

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

# TODO 1: data "terraform_remote_state" "orbital" — local backend, path
#         "${path.module}/orbital/terraform.tfstate"


# TODO 2: locals
#   dir      = "${path.module}/out/<environment>"
#   manifest = an object with
#                environment, colony (colony_name), domes, oxygen_reserve_days, protected,
#                station (orbital station_name), frequency_mhz (orbital relay_frequency_mhz),
#                docking_port (the orbital docking port for THIS environment)


# TODO 3: local_file "dome" — var.domes of them: <dir>/dome-1.txt, dome-2.txt, …
#         content: "Dome <n> of <colony_name> (<environment>)\n"


# TODO 4: local_file "manifest" — <dir>/manifest.json, content jsonencode(local.manifest)
#   - file_permission "0444" (read-only) when protected, otherwise "0644"
#   - a precondition: a protected world must keep at least 30 days of oxygen in reserve
#     (error_message: tell the caller what's wrong)


# TODO 5: local_file "vault" — ONLY when protected (0 or 1 of them):
#         <dir>/vault.json, holding the same content as the manifest (a sealed backup)
