# ⚔️ Quest 8.2 — The Heartbeat
# 📖 Read: book/src/08_living_planet/02_heartbeat.md
#
# The colony's memory: a Redis server. "Created" is not "alive", so the
# container has a healthcheck, and `wait = true` makes the Engine wait until
# Docker says the container is *healthy* before it calls the apply a success.
#
# ❌ But the heartbeat monitor never hears a beat: the apply waits, then fails
# with "container failed to be in healthy state".
#
#   TODO 1: fix the healthcheck. Redis listens on its default port (6379);
#           `redis-cli ping` answers PONG when the server is alive.
#   TODO 2: start Redis with append-only persistence. The container's command
#           should be: redis-server --appendonly yes
#           (`command` is a list: one element per word)
#   TODO 3: restart policy "unless-stopped"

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
  name  = "tfmars-heartbeat"
  image = docker_image.redis.image_id

  healthcheck {
    test     = ["CMD", "redis-cli", "-p", "6380", "ping"]
    interval = "1s"
    timeout  = "2s"
    retries  = 5
  }

  wait         = true
  wait_timeout = 15
}
