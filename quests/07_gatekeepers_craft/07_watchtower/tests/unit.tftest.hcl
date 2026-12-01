# 🛡️ The Gatekeepers of Quest 7.7 (fast unit tests) — don't edit me.
# Only plans, and a mocked random provider: runs in a blink.

mock_provider "random" {}

variables {
  colony = "ares-prime"
}

run "one_dome" {
  command = plan

  assert {
    condition     = output.domes_label == "1 dome"
    error_message = "One dome is singular, got ${output.domes_label}."
  }
}

run "many_domes" {
  command = plan

  variables {
    domes = 7
  }

  assert {
    condition     = output.domes_label == "7 domes"
    error_message = "Seven domes, got ${output.domes_label}."
  }
}

run "no_domes" {
  command = plan

  variables {
    domes = 0
  }

  expect_failures = [var.domes]
}
