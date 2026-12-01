# 🛡️ The Gatekeepers of Quest 2.2 — don't edit me.
#
# Each test file starts from an empty planet: nothing in out/ exists yet.

run "from_an_empty_planet" {
  command = apply

  assert {
    condition     = data.local_file.census_readback.content == local_file.census.content
    error_message = "census_readback should read back exactly what the census wrote."
  }

  assert {
    condition     = data.local_file.ignition_log.content == "engines lit\n"
    error_message = "ignition_log should read the log the ignition wrote. Got: ${jsonencode(data.local_file.ignition_log.content)}"
  }

  assert {
    condition     = local_file.report.content == "Census: population=${random_integer.population.result}. Ignition: engines lit.\n"
    error_message = "Unexpected report: ${local_file.report.content}"
  }
}
