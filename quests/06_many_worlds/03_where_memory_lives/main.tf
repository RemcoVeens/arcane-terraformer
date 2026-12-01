# ⚔️ Quest 6.3 — Where Memory Lives
# 📖 Read: book/src/06_many_worlds/03_where_memory_lives.md
#
# Until now the Memory of the Planet lived in ./terraform.tfstate, because
# no backend was declared (that's the default `local` backend). The Order
# wants the colony's memory kept in the archive: memory/colony.tfstate.
# Moving it the wrong way would make the Engine forget the founder — and
# conjure a new one. On the command line, in this folder:
#
#   1. terraform init && terraform apply     — the founder is born, ./terraform.tfstate appears
#   2. TODO: inside the terraform block below, declare a `local` backend
#            whose `path` is "memory/colony.tfstate"
#   3. just quest                            — watch the init gate refuse. Read why.
#   4. terraform init -migrate-state         — move the memory (answer: yes)
#   5. terraform plan                        — "No changes": the same founder, remembered elsewhere
#
# Then `just quest`.

terraform {
  required_version = ">= 1.7"
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

resource "random_pet" "founder" {
  length = 2
}

resource "local_file" "founding_stone" {
  filename = "${path.module}/out/founding_stone.txt"
  content  = "Here ${random_pet.founder.id} founded the colony.\n"
}

output "founder" {
  value = random_pet.founder.id
}
