# 🛡️ The Gatekeepers of Quest 4.7 — don't edit me.

variables {
  dome_name    = "tharsis-2"
  capacity     = 120
  airlock_code = "open-sesame-42"
}

run "a_proper_charter" {
  command = plan

  variables {
    tags = { biome = "desert", founded = "sol-12" }
  }

  assert {
    condition     = local_file.charter.content == "Dome tharsis-2 holds 120 souls. Tags: biome,founded\n"
    error_message = "Unexpected charter: ${local_file.charter.content}"
  }
}

run "the_code_is_whispered" {
  command = plan

  assert {
    condition     = issensitive(var.airlock_code)
    error_message = "airlock_code should be marked sensitive, so the Engine never prints it."
  }
}

# Every run below passes a bad value. The Gatekeepers EXPECT your validation
# to refuse it. "an expected failure ... did not occur" means: no ward caught it.

run "uppercase_name_is_refused" {
  command = plan
  variables { dome_name = "Tharsis" }
  expect_failures = [var.dome_name]
}

run "short_name_is_refused" {
  command = plan
  variables { dome_name = "th" }
  expect_failures = [var.dome_name]
}

run "long_name_is_refused" {
  command = plan
  variables { dome_name = "tharsis-north-quarter-7" }
  expect_failures = [var.dome_name]
}

run "name_starting_with_a_digit_is_refused" {
  command = plan
  variables { dome_name = "2-tharsis" }
  expect_failures = [var.dome_name]
}

run "empty_dome_is_refused" {
  command = plan
  variables { capacity = 0 }
  expect_failures = [var.capacity]
}

run "overcrowded_dome_is_refused" {
  command = plan
  variables { capacity = 501 }
  expect_failures = [var.capacity]
}

run "half_a_soul_is_refused" {
  command = plan
  variables { capacity = 12.5 }
  expect_failures = [var.capacity]
}

run "weak_code_is_refused" {
  command = plan
  variables { airlock_code = "1234" }
  expect_failures = [var.airlock_code]
}

run "the_edges_are_allowed" {
  command = plan

  variables {
    dome_name = "abc"
    capacity  = 500
  }

  assert {
    condition     = local_file.charter.content == "Dome abc holds 500 souls. Tags: \n"
    error_message = "A 3-letter name and capacity 500 are both allowed."
  }
}

# Last, because a null that slips through BREAKS the plan (and skips every run after it).
run "null_tags_mean_no_tags" {
  command = plan

  variables {
    tags = null
  }

  assert {
    condition     = local_file.charter.content == "Dome tharsis-2 holds 120 souls. Tags: \n"
    error_message = "With tags = null the charter should list no tags. Make the variable non-nullable."
  }
}
