# 🛡️ The Gatekeepers of Quest 8.1 — don't edit me.

run "the_greenhouse_grows" {
  command = apply

  assert {
    condition     = docker_image.nginx.name == "nginx:alpine"
    error_message = "The image should be nginx:alpine. Got: ${docker_image.nginx.name}"
  }

  assert {
    condition     = docker_image.nginx.keep_locally == true
    error_message = "Set keep_locally = true on the image, or every destroy deletes it and the next apply downloads it again."
  }

  assert {
    condition     = docker_container.greenhouse.name == "tfmars-greenhouse"
    error_message = "The container should be named tfmars-greenhouse. Got: ${docker_container.greenhouse.name}"
  }

  assert {
    condition     = docker_container.greenhouse.image == docker_image.nginx.image_id
    error_message = "The container's image should be docker_image.nginx.image_id (the sha256 ID), so a new image means a new container. Got: ${docker_container.greenhouse.image}"
  }

  assert {
    condition     = docker_container.greenhouse.restart == "unless-stopped" && contains(docker_container.greenhouse.env, "NGINX_ENTRYPOINT_QUIET_LOGS=1")
    error_message = "restart should be \"unless-stopped\" and env should contain \"NGINX_ENTRYPOINT_QUIET_LOGS=1\"."
  }

  assert {
    condition = try(alltrue([
      length(docker_container.greenhouse.ports) == 1,
      docker_container.greenhouse.ports[0].internal == 80,
      docker_container.greenhouse.ports[0].external == 18081,
      docker_container.greenhouse.ports[0].ip == "127.0.0.1",
    ]), false)
    error_message = "Expected one ports block: internal 80 → external 18081 on ip 127.0.0.1. Got: ${jsonencode(docker_container.greenhouse.ports)}"
  }
}
