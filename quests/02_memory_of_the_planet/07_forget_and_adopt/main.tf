# ⚔️ Quest 2.7 — Forget and Adopt
# 📖 Read: book/src/02_memory_of_the_planet/07_forget_and_adopt.md
#
# Two changes in the colony's memory, neither of which may destroy anything.
# What is live today is legacy/main.tf; the Oracle casts it in a scratch
# planet and scries this ritual against it.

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

resource "random_pet" "relay" {}

resource "local_file" "registry" {
  filename = "${path.module}/out/relay/registry.txt"
  content  = "Relay ${random_pet.relay.id} on duty.\n"
}

# The Archivists take over the old relay. Its file must STAY on disk, but
# this ritual must stop managing it. Deleting the block alone would make the
# Engine destroy the file.
#
# TODO 1: replace this resource block with a `removed` block for
#         local_file.old_relay, whose lifecycle says destroy = false.
resource "local_file" "old_relay" {
  filename = "${path.module}/out/relay/old_relay.txt"
  content  = "The old relay, built by ${random_pet.relay.id}.\n"
}

# The first settlers carved the dome access code by hand: R3dD0m3s
# It exists already, outside of any ritual. Adopt it, don't regenerate it.
#
# TODO 2: add an `import` block that imports the id "R3dD0m3s" into
#         random_string.dome_code. (random_string's import id is the value.)
#         Then run `terraform plan`: it should say "1 to import", and must not
#         plan to replace it. Leave the arguments below as they are.
resource "random_string" "dome_code" {
  length = 8
}

resource "local_file" "gate" {
  filename = "${path.module}/out/gate.txt"
  content  = "Dome gate code: ${random_string.dome_code.result}\n"
}
