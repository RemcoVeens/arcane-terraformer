# 🛡️ The Gatekeepers of Quest 8.2 — don't edit me.
#
# If this run fails with "container failed to be in healthy state", the
# healthcheck never succeeded: Docker ran its `test` command and it kept failing.

run "the_heart_beats" {
  command = apply

  assert {
    condition     = docker_container.memory.wait == true
    error_message = "Keep wait = true: the Engine must wait for a healthy container."
  }

  assert {
    condition     = contains(docker_container.memory.healthcheck[0].test, "ping") && !contains(docker_container.memory.healthcheck[0].test, "6380")
    error_message = "The healthcheck should ping Redis on its real port. Got: ${jsonencode(docker_container.memory.healthcheck[0].test)}"
  }

  assert {
    condition     = docker_container.memory.command == tolist(["redis-server", "--appendonly", "yes"])
    error_message = "command should be the list [\"redis-server\", \"--appendonly\", \"yes\"] (one element per word). Got: ${jsonencode(docker_container.memory.command)}"
  }

  assert {
    condition     = docker_container.memory.restart == "unless-stopped"
    error_message = "restart should be \"unless-stopped\". Got: \"${docker_container.memory.restart}\""
  }
}
