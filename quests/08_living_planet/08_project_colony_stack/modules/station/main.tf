# A station: one long-running container, restarted unless stopped.

terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.0"
    }
  }
}

# TODO 9: docker_container "this"
#   - name, image, command from the variables; restart "unless-stopped"
#   - joins var.network (networks_advanced)
#   - a `ports` block (ip 127.0.0.1) only when var.port is not null
#   - one `upload` block per entry in var.files
#   - a `mounts` block (type "volume") only when var.volume is not null
# `dynamic` blocks (Chapter 4) are your friend: a for_each over [] makes zero blocks.
