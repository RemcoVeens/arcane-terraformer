# 🛡️ The ritual as it was before the refactor — already cast on Mars.
# The Oracle (check.sh) casts this first, then plans yours on top. Don't edit me.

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

resource "random_pet" "habitat_name" {
  prefix = "hab"
}

resource "local_file" "habitat" {
  filename = "${path.module}/out/habitat.txt"
  content  = "🏠 Habitat ${random_pet.habitat_name.id} stands.\n"
}

resource "local_file" "logbook" {
  filename = "${path.module}/out/logbook.txt"
  content  = "📓 Day 1 in ${random_pet.habitat_name.id}.\n"
}

output "habitat_name" {
  value = random_pet.habitat_name.id
}
