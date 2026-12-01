output "name" {
  description = "The container's name."
  value       = docker_container.this.name
}

# TODO 1: an output `url` — "http://<ip>:<external port>", built from the
# container's first `ports` block: its `ip` and its `external` attribute
# (the port Docker picked). For example: http://127.0.0.1:32771
