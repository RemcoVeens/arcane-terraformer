# ⚔️ Quest 8.6 — The Last Resort
# 📖 Read: book/src/08_living_planet/06_last_resort.md
#
# Docker says the container is running. But does it *answer*? No resource in
# the docker provider can tell. When nothing else can, a Terraformer reaches —
# reluctantly — for a provisioner.
#
#   TODO: a `terraform_data` resource named `smoke_test`
#     - triggers_replace = the container's id
#         (a new container → a new smoke test; same container → nothing to do)
#     - a provisioner "local-exec" that runs, in the quest folder
#       (working_dir = path.module):
#           mkdir -p out && curl -fsS --retry 10 --retry-all-errors --retry-delay 1 -o out/smoke.html <the url>
#       Use local.url for <the url>.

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

resource "docker_image" "nginx" {
  name         = "nginx:alpine"
  keep_locally = true
}

resource "docker_container" "web" {
  name  = "tfmars-lastresort-web"
  image = docker_image.nginx.image_id

  ports {
    internal = 80
    external = 18086
    ip       = "127.0.0.1"
  }

  # `upload` writes a file into the container before it starts.
  upload {
    file    = "/usr/share/nginx/html/index.html"
    content = "<h1>The Greenhouse is open</h1>\n"
  }
}

locals {
  url = "http://localhost:${docker_container.web.ports[0].external}/"
}

