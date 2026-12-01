# ⚔️ Quest 5.0 — The First Sigil
# 📖 Read: book/src/05_sigils_of_the_order/00_first_sigil.md
#
# This folder is the ROOT module: the one you run `terraform` in.
# In modules/habitat/ lies a CHILD module — a sigil the Order already carved.
# Read modules/habitat/main.tf first: it takes two inputs and gives one output.
#
# You don't copy its resources here. You CALL it.
#
# (When you run terraform yourself: after adding a module block, run
#  `terraform init` again — the Engine must "install" the module first.)

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

# TODO 1: call the habitat sigil as a module named `alpha`:
#   - source  = "./modules/habitat"
#   - name    = "alpha"
#   - out_dir = "${path.module}/out"


# TODO 2: call the SAME sigil a second time, as a module named `beta`,
#         with name = "beta" (same source, same out_dir).


# TODO 3: two outputs that echo the module's `path` output:
#   alpha_path — the path of module alpha's habitat file
#   beta_path  — the path of module beta's habitat file
#   (A module's outputs are read as module.<NAME>.<OUTPUT>.)
