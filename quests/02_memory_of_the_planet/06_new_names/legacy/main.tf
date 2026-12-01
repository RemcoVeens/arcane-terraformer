# 📜 The LEGACY ritual of Quest 2.6 — what is live on the planet today. Don't edit me.
#
# The Oracle casts this into a scratch planet, then scries YOUR main.tf
# against that memory. Your refactor must not destroy anything.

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

resource "random_pet" "p1" {}

resource "random_pet" "p2" {}

resource "local_file" "dome_a" {
  filename = "${path.module}/out/domes/north.txt"
  content  = "North dome, kept by ${random_pet.p1.id}\n"
}

resource "local_file" "dome_b" {
  filename = "${path.module}/out/domes/south.txt"
  content  = "South dome, kept by ${random_pet.p2.id}\n"
}

resource "terraform_data" "thing" {
  input = "beacon of the domes"
}
