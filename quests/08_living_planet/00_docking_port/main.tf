# ⚔️ Quest 8.0 — The Docking Port
# 📖 Read: book/src/08_living_planet/00_docking_port.md
#
# ❌ The colony's first real infrastructure: a Docker network. The ritual was
# copied from an old Windows tutorial and has two mistakes. Run `just quest`
# after each fix and read what the Engine says.
#
#   TODO 1: the Engine can't find the `docker` provider. It is not made by
#           HashiCorp: tell the Engine where it lives (source "kreuzwerker/docker").
#   TODO 2: the provider block points at a Docker daemon that doesn't exist on
#           your machine. Point `host` at your local daemon instead. On Linux
#           that's the socket "unix:///var/run/docker.sock" — `docker context ls`
#           shows yours under DOCKER ENDPOINT.

terraform {
  required_version = ">= 1.7"
  required_providers {
    docker = {
      version = "~> 4.0"
    }
  }
}

provider "docker" {
  host = "tcp://localhost:2375"
}

resource "docker_network" "dock" {
  name = "tfmars-dock"
}

output "network_id" {
  value = docker_network.dock.id
}
