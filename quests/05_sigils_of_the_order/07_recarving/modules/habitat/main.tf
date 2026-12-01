# 🔮 The Order's standard Habitat Sigil. Complete; don't change it.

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

variable "out_dir" {
  description = "Folder to write the habitat's files into."
  type        = string
}

variable "prefix" {
  description = "First word of the habitat's name."
  type        = string
  default     = "hab"
}

resource "random_pet" "name" {
  prefix = var.prefix
}

resource "local_file" "habitat" {
  filename = "${var.out_dir}/habitat.txt"
  content  = "🏠 Habitat ${random_pet.name.id} stands.\n"
}

resource "local_file" "logbook" {
  filename = "${var.out_dir}/logbook.txt"
  content  = "📓 Day 1 in ${random_pet.name.id}.\n"
}

output "name" {
  description = "The habitat's name."
  value       = random_pet.name.id
}

output "habitat_path" {
  description = "Path of the habitat file."
  value       = local_file.habitat.filename
}
