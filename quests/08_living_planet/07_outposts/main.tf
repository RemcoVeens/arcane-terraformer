# ⚔️ Quest 8.7 — Signposts to the Outposts
# 📖 Read: book/src/08_living_planet/07_outposts.md
#
# Every outpost is the same thing: one nginx container showing one message.
# So it is a module: modules/outpost. One image is pulled here, in the root,
# and shared by every outpost.
#
# The outpost doesn't pick a host port: Docker chooses a free one, and the
# Engine only learns which after apply. Signposts (URLs) must be built from
# what Docker reports, not from what you hope.
#
#   TODO 1: finish modules/outpost/outputs.tf (the `url` output)
#   TODO 2: call the module once per entry in var.outposts (for_each), with
#             name     = "tfmars-outpost-<the key>"
#             message  = the value
#             image_id = the image's image_id
#   TODO 3: an output `urls`: a map from outpost key to that outpost's url

terraform {
  required_version = ">= 1.7"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.0"
    }
  }
}

provider "docker" {}

variable "outposts" {
  description = "Outpost name → the message its signpost shows."
  type        = map(string)
  default = {
    north = "Outpost North: all quiet."
    south = "Outpost South: dust storm incoming."
  }
}

resource "docker_image" "nginx" {
  name         = "nginx:alpine"
  keep_locally = true
}

