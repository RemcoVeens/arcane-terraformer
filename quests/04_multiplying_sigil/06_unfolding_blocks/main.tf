# ⚔️ Quest 4.6 — Unfolding Blocks
# 📖 Read: book/src/04_multiplying_sigil/06_unfolding_blocks.md
#
# A dome is described as a container (the docker provider — you'll meet it for
# real in Chapter 8). You do NOT need Docker for this quest: the Gatekeepers
# only scry, and they use a mock provider.
#
# The airlocks and wards are written out by hand, one block each. Someone
# added an airlock to the variable, and the ritual didn't notice.
#
# TODO 1: replace the hand-written `ports` blocks with ONE `dynamic "ports"`
#         block that unfolds a ports block per entry of var.airlocks:
#           internal = the airlock's port
#           external = the airlock's port + 10000
# TODO 2: replace the hand-written `labels` block with a `dynamic "labels"`
#         block over var.wards (label = the key, value = the value).
#         Bonus: name its iterator `ward`, so you write ward.key instead of labels.key.

terraform {
  required_version = ">= 1.7"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.0"
    }
  }
}

variable "airlocks" {
  description = "The dome's airlocks: name → port inside the dome."
  type        = map(number)
  default = {
    east  = 8082
    north = 8080
    south = 8081
  }
}

variable "wards" {
  description = "Wards (labels) woven into the dome."
  type        = map(string)
  default = {
    district = "tharsis"
    order    = "arcane"
  }
}

resource "docker_container" "dome" {
  name  = "dome-tharsis"
  image = "nginx:alpine"

  ports {
    internal = 8080
    external = 18080
  }

  ports {
    internal = 8081
    external = 18081
  }

  labels {
    label = "order"
    value = "arcane"
  }
}
