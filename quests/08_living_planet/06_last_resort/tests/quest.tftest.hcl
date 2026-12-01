# 🛡️ The Gatekeepers of Quest 8.6 — don't edit me.

run "the_smoke_clears" {
  command = apply

  assert {
    condition     = terraform_data.smoke_test.triggers_replace == docker_container.web.id
    error_message = "smoke_test's triggers_replace should be docker_container.web.id, so a new container gets a new smoke test."
  }

  assert {
    condition     = strcontains(try(file("${path.module}/out/smoke.html"), "<no file>"), "The Greenhouse is open")
    error_message = "out/smoke.html should hold the page curl fetched from the container. It holds: ${try(file("${path.module}/out/smoke.html"), "<no file>")}"
  }
}
