# ⚔️ Quest 2.5 — Recast
# 📖 Read: book/src/02_memory_of_the_planet/05_recast.md
#
# The reactor core is glitching. Its configuration is fine — nothing in this
# file needs to change for it — the core itself just needs to be rebuilt.
# That's what `-replace` is for. Inside this folder:
#
#   1. terraform init && terraform apply
#   2. terraform apply -replace=terraform_data.reactor_core
#      (read the plan: what else gets replaced, and why?)
#   3. cat out/ignitions.log   — every time a core is created, it signs here
#
# The colony seed, on the other hand, must NEVER be destroyed: everything
# else is derived from it.
#
#   4. TODO: add a lifecycle block to random_id.colony_seed that forbids
#      destroying it. Run `terraform apply` again (it should change nothing).
#   5. Try `terraform plan -replace=random_id.colony_seed` — the Engine refuses.
#
# Then `just quest`. The Oracle reads the ignitions log and the state.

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

resource "random_id" "colony_seed" {
  byte_length = 8
  lifecycle {
    prevent_destroy = trua
  }
}

resource "terraform_data" "reactor_core" {
  input = random_id.colony_seed.hex

  # Every new core signs the ignitions log with its own id and the seed.
  provisioner "local-exec" {
    command = "mkdir -p '${path.module}/out' && echo 'core ${self.id} seed ${self.input}' >> '${path.module}/out/ignitions.log'"
  }
}

resource "local_file" "core_status" {
  filename = "${path.module}/out/core_status.txt"
  content  = "Core ${terraform_data.reactor_core.id} online.\n"
}
