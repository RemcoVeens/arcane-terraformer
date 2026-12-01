# 🛡️ The Gatekeepers of Quest 4.8 — don't edit me.
#
# override_resource lets the Gatekeepers decide what the plant "turned out" to produce.
# Note: inside `terraform test` a failing check block FAILS the run, unless it is
# listed in expect_failures. In a real plan or apply it is only a warning.

run "a_healthy_plant" {
  command = apply

  override_resource {
    target = random_integer.oxygen_output
    values = { result = 55 }
  }

  assert {
    condition     = local_file.plant.content == "Oxygen plant: 55 kg/day for 40 colonists\n"
    error_message = "A healthy plant (55 kg/day for 40 colonists, need 33.6) should simply be built. Got: ${local_file.plant.content}"
  }
}

run "a_thin_margin_is_an_omen" {
  command   = apply
  state_key = "thin"

  variables {
    colonists = 45 # needs 37.8 kg/day; 1.5 × that is 56.7
  }

  override_resource {
    target = random_integer.oxygen_output
    values = { result = 40 }
  }

  # The check must complain...
  expect_failures = [check.oxygen_margin]

  # ...but the plant must still be built.
  assert {
    condition     = local_file.plant.content == "Oxygen plant: 40 kg/day for 45 colonists\n"
    error_message = "A thin margin is only an omen: the plant should still be built."
  }
}

run "too_many_colonists_is_refused" {
  command   = plan
  state_key = "crowded"

  override_resource {
    target          = random_integer.oxygen_output
    values          = { result = 90 } # plenty of oxygen — too many lungs
    override_during = plan
  }

  variables {
    colonists = 61
  }

  expect_failures = [local_file.plant]
}

run "a_weak_plant_breaks_the_oath" {
  command   = apply
  state_key = "weak"

  variables {
    colonists = 50 # needs 42 kg/day
  }

  override_resource {
    target = random_integer.oxygen_output
    values = { result = 30 }
  }

  expect_failures = [random_integer.oxygen_output]
}
