# ⚔️ Quest 8.1 — The Greenhouse
# 📖 Read: book/src/08_living_planet/01_greenhouse.md
#
# The first living thing on Mars: a web server in a container.
# Two resources: an image (the seed) and a container (the plant).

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

# TODO 1: a `docker_image` named `nginx`
#   - name         = "nginx:alpine"
#   - keep_locally = true     (don't delete the image when the ritual is unmade)


# TODO 2: a `docker_container` named `greenhouse`
#   - name    = "tfmars-greenhouse"
#   - image   = the image's `image_id` (a reference, not the string "nginx:alpine")
#   - restart = "unless-stopped"
#   - env     = one variable: NGINX_ENTRYPOINT_QUIET_LOGS=1
#   - a `ports` block: container port 80 published on host port 18081, bound to 127.0.0.1


output "url" {
  value = "http://localhost:18081"
}
