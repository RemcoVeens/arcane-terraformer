# 📜 The LEGACY ritual of Quest 2.7 — what is live on the planet today. Don't edit me.
#
# The Oracle casts this into a scratch planet, then scries YOUR main.tf
# against that memory.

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

resource "local_file" "old_relay" {
  filename = "${path.module}/out/relay/old_relay.txt"
  content  = "The old relay, built by ${random_pet.relay.id}.\n"
}
