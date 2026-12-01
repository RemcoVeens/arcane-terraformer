# 🛡️ The Gatekeepers of Quest 1.5 — don't edit me.

variables {
  colony_name = "Ares Prime"
}

run "defaults_fill_the_gaps" {
  command = plan

  assert {
    condition     = output.banner == "Ares Prime — Per aspera ad Martem"
    error_message = "With only colony_name given, the banner should use the default motto. Got: ${output.banner}"
  }

  assert {
    condition     = output.daily_rations == 12
    error_message = "With the default crew_size of 4, daily_rations should be 12."
  }
}

run "callers_can_answer" {
  command = plan

  variables {
    colony_name = "Olympus Station"
    crew_size   = 9
    motto       = "Higher than any mountain"
  }

  assert {
    condition     = output.banner == "Olympus Station — Higher than any mountain"
    error_message = "The banner should use the colony_name and motto that were passed in."
  }

  assert {
    condition     = output.daily_rations == 27
    error_message = "A crew of 9 needs 27 daily rations."
  }
}

run "numbers_arrive_as_strings" {
  command = plan

  # On the command line (-var crew_size=5) everything is a string.
  # A `number` type constraint converts it for you.
  variables {
    crew_size = "5"
  }

  assert {
    condition     = output.crew_size == 5
    error_message = "crew_size arrived as the string \"5\" and stayed a string. Declare it with type = number."
  }
}
