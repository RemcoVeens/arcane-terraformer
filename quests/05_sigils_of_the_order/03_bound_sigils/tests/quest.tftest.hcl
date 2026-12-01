# 🛡️ The Gatekeepers of Quest 5.3 — don't edit me.

run "the_sigils_are_bound" {
  command = apply

  assert {
    condition     = module.habitat.address == "Ares @ ${module.survey.site.name} (${module.survey.site.latitude}, ${module.survey.site.longitude})"
    error_message = "The habitat should be named \"Ares\" and built on the survey's site (site = module.survey.site). Its address is: ${module.habitat.address}"
  }

  assert {
    condition     = output.address == module.habitat.address
    error_message = "Output address should be module.habitat.address."
  }

  assert {
    condition     = output.relay_path == "./out/relay.log"
    error_message = "Output relay_path should be the relay's path, in $${path.module}/out. Got: ${output.relay_path}"
  }

  assert {
    condition     = file(output.relay_path) == "📡 ${module.habitat.address}\n"
    error_message = "The relay should broadcast exactly one message: the habitat's address (messages = [module.habitat.address])."
  }
}
