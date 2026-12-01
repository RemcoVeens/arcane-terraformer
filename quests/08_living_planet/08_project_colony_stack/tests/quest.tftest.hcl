# 🛡️ The Gatekeepers of Project 8.8 — don't edit me.
#
# They use their own prefix and port, so they don't collide with a colony
# you brought to life with `just play 8`.

variables {
  prefix      = "tfmars-colonytest"
  web_port    = 18098
  colony_name = "Gatekeeper Station"
  crew        = ["Ilya", "Noor", "Tomas"]
}

run "the_colony_lives" {
  command = apply

  assert {
    condition     = output.network == "tfmars-colonytest-net"
    error_message = "network should be the network's name, <prefix>-net. Got: ${output.network}"
  }

  assert {
    condition     = output.url == "http://127.0.0.1:18098"
    error_message = "url should be http://127.0.0.1:<web_port>. Got: ${output.url}"
  }

  assert {
    condition     = output.cache_address == "tfmars-colonytest-cache:6379"
    error_message = "cache_address should be <prefix>-cache:6379. Got: ${output.cache_address}"
  }

  assert {
    condition     = module.cache.url == null
    error_message = "The cache must not publish a port: its url should be null. Got: ${coalesce(module.cache.url, "null")}"
  }

  assert {
    condition     = module.web.name == "tfmars-colonytest-web"
    error_message = "The web station should be named <prefix>-web. Got: ${module.web.name}"
  }

  assert {
    condition     = length(random_password.cache.result) == 24 && !random_password.cache.special
    error_message = "random_password.cache should be 24 characters, without special characters."
  }

  assert {
    condition     = docker_volume.cache.name == "tfmars-colonytest-cache-data"
    error_message = "The cache volume should be named <prefix>-cache-data. Got: ${docker_volume.cache.name}"
  }

  assert {
    condition     = terraform_data.smoke_test.triggers_replace == module.web.id
    error_message = "smoke_test should be replaced whenever the web container is: triggers_replace = module.web.id."
  }

  assert {
    condition = alltrue([
      for word in ["Gatekeeper Station", "<li>Noor</li>", "tfmars-colonytest-cache"] :
      strcontains(try(file("${path.module}/out/smoke.html"), ""), word)
    ])
    error_message = "out/smoke.html (what curl fetched from the web station) should show the colony name, each crew member as <li>, and the cache's name. It holds: ${try(file("${path.module}/out/smoke.html"), "<no file>")}"
  }
}

run "the_memory_answers" {
  command = apply

  module {
    source = "./tests/probe"
  }

  variables {
    name          = "tfmars-colonytest-probe"
    network       = run.the_colony_lives.network
    cache_address = run.the_colony_lives.cache_address
    password      = run.the_colony_lives.cache_password
  }

  assert {
    condition     = output.reply == "PONG"
    error_message = "A probe on the colony network logged in to ${var.cache_address} with the cache password and asked for a PING. It got: ${output.reply}"
  }
}
