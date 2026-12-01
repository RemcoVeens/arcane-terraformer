# 🛡️ The Gatekeepers of Quest 2.3 — don't edit me.
#
# The runs share one state, like three applies in a row.

run "founding_day" {
  command = apply

  assert {
    condition     = output.stone == "Founded under governor Ilya.\n"
    error_message = "The founding stone should name the first governor. Got: ${output.stone}"
  }
}

run "a_new_governor" {
  command = apply

  variables {
    governor = "Noor"
  }

  assert {
    condition     = output.stone == "Founded under governor Ilya.\n"
    error_message = "Nobody re-carves the founding stone: it should still say Ilya, but it says: ${output.stone}Use lifecycle { ignore_changes = [...] }."
  }

  assert {
    condition     = output.reactor_key == run.founding_day.reactor_key
    error_message = "The reactor did not change, so its key must stay the same."
  }
}

run "a_new_reactor" {
  command = apply

  variables {
    governor      = "Noor"
    reactor_model = "mk2"
  }

  assert {
    condition     = output.reactor_key != run.founding_day.reactor_key
    error_message = "The reactor changed (mk1 → mk2), so the key must be regenerated — but it is still ${output.reactor_key}. Use lifecycle { replace_triggered_by = [...] }."
  }

  assert {
    condition     = output.stone == "Founded under governor Ilya.\n"
    error_message = "The founding stone should still name Ilya."
  }
}
