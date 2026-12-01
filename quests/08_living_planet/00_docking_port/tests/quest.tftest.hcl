# 🛡️ The Gatekeepers of Quest 8.0 — don't edit me.

run "the_dock_opens" {
  command = apply

  assert {
    condition     = docker_network.dock.name == "tfmars-dock"
    error_message = "The network should be called tfmars-dock. Got: ${docker_network.dock.name}"
  }

  assert {
    condition     = docker_network.dock.driver == "bridge"
    error_message = "A local network should use Docker's default bridge driver. Got: ${docker_network.dock.driver}"
  }

  assert {
    condition     = length(output.network_id) == 64
    error_message = "network_id should be the 64-character ID the Docker daemon gave the network. Got: ${output.network_id}"
  }
}
