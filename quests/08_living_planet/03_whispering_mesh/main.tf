# ⚔️ Quest 8.3 — The Whispering Mesh
# 📖 Read: book/src/08_living_planet/03_whispering_mesh.md
#
# Two containers: `memory` (a Redis server) and `probe`, a one-shot container
# that asks "memory" for a PING and exits. Its output lands in the attribute
# `container_logs`. Right now the probe answers:
#   Could not connect to Redis at memory:6379: Name does not resolve
# Both containers sit on Docker's default bridge network, where containers
# cannot find each other by name.
#
#   TODO 1: a `docker_network` named `mesh`: name "tfmars-mesh", internal = true
#           (a private network: no traffic to or from the outside world)
#   TODO 2: attach `memory` to the mesh with a `networks_advanced` block,
#           with the alias "memory" (the name the probe uses)
#   TODO 3: attach `probe` to the mesh too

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

resource "docker_image" "redis" {
  name         = "redis:alpine"
  keep_locally = true
}

resource "docker_container" "memory" {
  name  = "tfmars-mesh-memory"
  image = docker_image.redis.image_id

  healthcheck {
    test     = ["CMD", "redis-cli", "ping"]
    interval = "1s"
    timeout  = "2s"
    retries  = 10
  }
  wait = true
}

resource "docker_container" "probe" {
  name    = "tfmars-mesh-probe"
  image   = docker_image.redis.image_id
  command = ["redis-cli", "-h", "memory", "ping"]

  # Run once, wait for it to finish, keep what it printed.
  must_run = false
  attach   = true
  logs     = true

  # The command talks to "memory", but nothing in this block *references*
  # docker_container.memory — so tell the Engine about the dependency.
  depends_on = [docker_container.memory]
}

output "probe_said" {
  value = trimspace(docker_container.probe.container_logs)
}
