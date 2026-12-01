# 🏗️ Project 8.8 — The Colony Stack
# 📖 Read: book/src/08_living_planet/08_project_colony_stack.md
#
# Everything from Chapter 8, in one ritual: a web front (nginx) and a memory
# (Redis) on a private network, both built from one local module.
#
#   main.tf                       — this file: the stack
#   variables.tf                  — done
#   outputs.tf                    — TODO
#   modules/station/variables.tf  — done: the module's contract
#   modules/station/main.tf       — TODO: one container
#   modules/station/outputs.tf    — TODO
#   templates/index.html.tftpl    — done: the colony's status page
#
# The book page has the full specification; tests/ is the exact contract.
# When it passes: `just play 8` brings the colony to life, `just unplay 8` ends it.

terraform {
  required_version = ">= 1.7"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "docker" {}

# TODO 1: docker_network "colony" — named "<prefix>-net"


# TODO 2: two images, both kept locally: nginx:alpine and redis:alpine


# TODO 3: docker_volume "cache" — named "<prefix>-cache-data"


# TODO 4: random_password "cache" — 24 characters, no special characters


# TODO 5: module "cache" (source ./modules/station)
#   name    = "<prefix>-cache", the redis image, on the colony network
#   command = redis-server --appendonly yes --requirepass <the password>
#   volume  = the cache volume, mounted at /data
#   (no port: the memory is only reachable from inside the network)


# TODO 6: module "web" (source ./modules/station)
#   name  = "<prefix>-web", the nginx image, on the colony network
#   port  = 80 inside, var.web_port outside
#   files = one file, /usr/share/nginx/html/index.html, rendered from
#           templates/index.html.tftpl with colony, crew and cache (the cache's container name)


# TODO 7: terraform_data "smoke_test" — replaced whenever the web container is,
#   with a local-exec provisioner (in path.module) that runs
#     mkdir -p out && curl -fsS --retry 10 --retry-all-errors --retry-delay 1 -o out/smoke.html <web url>
