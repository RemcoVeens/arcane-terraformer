# ⚔️ Quest 2.4 — The Unbroken Shelter
# 📖 Read: book/src/02_memory_of_the_planet/04_unbroken_shelter.md
#
# When the shelter's design changes, the Engine replaces it: by default it
# DESTROYS the old shelter first, then creates the new one. For a moment the
# colonists stand outside, in -60 °C. Unacceptable.
#
# TODO 1: add a lifecycle block so the new shelter is created BEFORE the old
#         one is destroyed.
#
# TODO 2: that alone breaks something: try it, and read the Gatekeepers'
#         complaint. Old and new shelter use the same filename, so destroying
#         the old one deletes the new one's file! Give every design its own
#         filename, still in out/ and starting with "shelter-", e.g.
#           "${path.module}/out/shelter-${substr(sha1(var.design), 0, 8)}.txt"
#         (sha1 turns the design into a fingerprint; substr keeps 8 characters.)

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "design" {
  description = "The shelter's design."
  type        = string
  default     = "geodesic dome"
}

resource "local_file" "shelter" {
  filename = "${path.module}/out/shelter-${substr(sha1(var.design), 0, 8)}.txt"
  content  = "Shelter of design: ${var.design}\n"
  lifecycle {
    create_before_destroy = true
  }
}

output "shelter_path" {
  value = local_file.shelter.filename
}
