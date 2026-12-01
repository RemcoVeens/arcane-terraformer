# ⚔️ Quest 6.5 — Many Worlds
# 📖 Read: book/src/06_many_worlds/05_many_worlds.md
#
# Workspaces: one folder, one backend, several named memories. The ritual can
# ask which one it is cast in: terraform.workspace.
#
# TODO 1–3 below make the ritual workspace-aware. Then, on the command line:
#   4. terraform workspace new dev    → terraform apply
#   5. terraform workspace new prod   → terraform apply
#   6. terraform workspace list / show, and look inside terraform.tfstate.d/
#
# Then `just quest`. (The Gatekeepers scry in whatever workspace you have
# selected. The Oracle inspects both worlds.)

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

locals {
  # TODO 1: the name of the current workspace (not a hard-coded string!)
  world = "TODO"

  # The prod world gets 5 domes. Every other world (dev, default, …) gets 1.
  # TODO 2: look up the current world in this map, falling back to 1 — see lookup()
  dome_counts = { prod = 5 }
  domes       = 0
}

resource "local_file" "colony" {
  # TODO 3: every world shares this folder on disk! Give each world its own file:
  #         out/<world>/colony.txt
  filename = "${path.module}/out/colony.txt"
  content  = "World ${local.world}: ${local.domes} domes.\n"
}

output "world" {
  value = local.world
}

output "domes" {
  value = local.domes
}
