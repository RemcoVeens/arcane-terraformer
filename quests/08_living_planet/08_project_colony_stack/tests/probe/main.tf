# 🛡️ A helper for the Gatekeepers of Project 8.8 — don't edit me.
# A one-shot container that joins the colony network and asks the cache for a PING.

terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.0"
    }
  }
}

variable "name" {
  type = string
}

variable "network" {
  type = string
}

variable "cache_address" {
  type = string
}

variable "password" {
  type      = string
  sensitive = true
}

resource "docker_image" "redis" {
  name         = "redis:alpine"
  keep_locally = true
}

resource "docker_container" "probe" {
  name     = var.name
  image    = docker_image.redis.image_id
  command  = ["redis-cli", "-u", "redis://:${var.password}@${var.cache_address}", "--no-auth-warning", "ping"]
  must_run = false
  attach   = true
  logs     = true

  networks_advanced {
    name = var.network
  }
}

output "reply" {
  value = trimspace(docker_container.probe.container_logs)
}
