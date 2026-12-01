# ⚔️ Quest 8.4 — The Deep Archive
# 📖 Read: book/src/08_living_planet/04_deep_archive.md
#
# The scribe is a one-shot container: it appends the visitor's name to
# /data/visitors.log, prints the whole log and exits. Change the visitor and
# the container is *replaced*: the old one is destroyed, a new one created.
#
# ❌ The Gatekeepers send Ilya, then Noor. The second scribe only remembers
# Noor: /data lived in the old container's own filesystem and was destroyed
# with it. Data that must outlive a container belongs in a volume.
#
#   TODO 1: a `docker_volume` named `archive`, with name "tfmars-archive"
#   TODO 2: mount it into the scribe at /data with a `mounts` block
#           (type "volume", source = the volume's name, target "/data")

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

variable "visitor" {
  description = "Who visits the archive today."
  type        = string
  default     = "Ilya"
}

resource "docker_image" "busybox" {
  name         = "busybox:1.37"
  keep_locally = true
}

resource "docker_container" "scribe" {
  name     = "tfmars-scribe"
  image    = docker_image.busybox.image_id
  env      = ["VISITOR=${var.visitor}"]
  command  = ["sh", "-c", "mkdir -p /data && echo \"$VISITOR\" >> /data/visitors.log && cat /data/visitors.log"]
  must_run = false
  attach   = true
  logs     = true
}

output "visitors" {
  value = split("\n", trimspace(docker_container.scribe.container_logs))
}
