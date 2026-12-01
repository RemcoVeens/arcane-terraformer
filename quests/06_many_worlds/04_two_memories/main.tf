# ⚔️ Quest 6.4 — Two Memories
# 📖 Read: book/src/06_many_worlds/04_two_memories.md
#
# One ritual, two worlds: a test colony (dev) and the real one (prod). They
# must share the ritual but NEVER the memory. The backend block can't contain
# variables, so the memory's location is given at `init` time instead.
#
# TODO 1: in the terraform block below, declare an EMPTY local backend:  backend "local" {}
# TODO 2: create two backend config files in this folder:
#           dev.backend.hcl   →  path = "memories/dev.tfstate"
#           prod.backend.hcl  →  path = "memories/prod.tfstate"
# Then, on the command line:
#   3. terraform init -backend-config=dev.backend.hcl
#      terraform apply -var world=dev
#   4. terraform init -reconfigure -backend-config=prod.backend.hcl
#      terraform apply -var world=prod
#
# Then `just quest`. (Think: why -reconfigure here, and not -migrate-state?)

terraform {
  required_version = ">= 1.7"
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

variable "world" {
  description = "Which world this memory belongs to."
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.world)
    error_message = "world must be \"dev\" or \"prod\"."
  }
}

resource "random_pet" "governor" {
  prefix = var.world
}

output "world" {
  value = var.world
}

output "governor" {
  value = random_pet.governor.id
}
