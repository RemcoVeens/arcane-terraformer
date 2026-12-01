# 🛡️ The Gatekeepers of Quest 6.4 — don't edit me.
#
# Tests ignore the backend (they keep their own temporary memory), so they
# only check the ritual. The Oracle checks your two memories.

run "a_dev_world" {
  command = plan

  variables {
    world = "dev"
  }

  assert {
    condition     = random_pet.governor.prefix == "dev"
    error_message = "In the dev world, the governor's name should start with dev."
  }
}

run "no_third_world" {
  command = plan

  variables {
    world = "staging"
  }

  expect_failures = [var.world]
}
