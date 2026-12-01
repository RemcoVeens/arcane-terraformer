# The outpost module: one nginx container serving one message.
# This file is complete — the TODO is in outputs.tf.

terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.0"
    }
  }
}

variable "name" {
  description = "Container name (must be unique on this Docker host)."
  type        = string
}

variable "message" {
  description = "What the signpost says."
  type        = string
}

variable "image_id" {
  description = "ID of an nginx image that is already pulled."
  type        = string
}

resource "docker_container" "this" {
  name  = var.name
  image = var.image_id

  # No `external`: Docker picks a free host port.
  ports {
    internal = 80
    ip       = "127.0.0.1"
  }

  upload {
    file    = "/usr/share/nginx/html/index.html"
    content = "<h1>${var.message}</h1>\n"
  }
}
