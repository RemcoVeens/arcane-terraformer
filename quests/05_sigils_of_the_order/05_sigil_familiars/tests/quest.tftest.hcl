# 🛡️ The Gatekeepers of Quest 5.5 — don't edit me.

run "the_outposts_watch" {
  command = apply

  assert {
    condition     = keys(output.outposts) == ["deimos", "phobos"]
    error_message = "There should be one outpost per moon. Got: ${jsonencode(keys(output.outposts))}"
  }

  assert {
    condition     = startswith(output.outposts.phobos, "phobos-") && startswith(output.outposts.deimos, "deimos-")
    error_message = "Each outpost's callsign should start with its moon. Got: ${jsonencode(output.outposts)}"
  }
}
