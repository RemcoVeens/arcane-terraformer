# 🛡️ The Gatekeepers of Quest 8.3 — don't edit me.

run "the_mesh_whispers" {
  command = apply

  assert {
    condition     = docker_network.mesh.name == "tfmars-mesh" && docker_network.mesh.internal == true
    error_message = "The network should be named tfmars-mesh, with internal = true."
  }

  assert {
    condition     = output.probe_said == "PONG"
    error_message = "The probe asked \"memory\" for a PING and got: ${output.probe_said} — are both containers on the mesh, and is \"memory\" an alias of the Redis container there?"
  }

  assert {
    condition     = one(docker_container.memory.networks_advanced).name == docker_network.mesh.id || one(docker_container.memory.networks_advanced).name == docker_network.mesh.name
    error_message = "memory should be attached to the mesh with one networks_advanced block."
  }

  assert {
    condition     = contains(one(docker_container.memory.networks_advanced).aliases, "memory")
    error_message = "memory's networks_advanced block should have the alias \"memory\"."
  }
}
