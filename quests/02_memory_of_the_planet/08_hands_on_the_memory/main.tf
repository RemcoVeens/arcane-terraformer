# ⚔️ Quest 2.8 — Hands on the Memory
# 📖 Read: book/src/02_memory_of_the_planet/08_hands_on_the_memory.md
#
# moved and removed blocks are the reviewed, repeatable way. But sometimes you
# must reach into the memory by hand: a one-off fix, a state split, a version
# of Terraform too old for blocks. This time: NO moved or removed blocks.
# Inside this folder:
#
#   1. terraform init && terraform apply
#   2. Rename random_pet.scribe to random_pet.chronicler in this file (fix
#      the reference in local_file.chronicle too). Run `terraform plan`: it
#      wants to destroy and create. Don't apply! Instead, move the memory:
#        terraform state mv <old address> <new address>
#      and plan again: "No changes."
#   3. The draft is finished: delete the `local_file.draft` block from this
#      file, but its file out/draft.txt must stay on disk. Make the Engine
#      forget it:
#        terraform state rm <address>
#   4. terraform plan → "No changes." Then `just quest`.
#
# Look around afterwards: every state command left a terraform.tfstate.*.backup.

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

resource "random_pet" "scribe" {
  length = 3
}

resource "local_file" "chronicle" {
  filename = "${path.module}/out/chronicle.txt"
  content  = "The chronicle of Mars, kept by ${random_pet.scribe.id}.\n"
}

resource "local_file" "draft" {
  filename = "${path.module}/out/draft.txt"
  content  = "Draft: the first winter was long.\n"
}
