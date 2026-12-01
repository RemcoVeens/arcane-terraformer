# 🛡️ The Gatekeepers of Quest 1.1 — don't edit me.

run "the_runes_are_readable" {
  command = plan

  assert {
    condition     = output.colony_name == "Ares Prime"
    error_message = "colony_name should be the string \"Ares Prime\"."
  }

  assert {
    condition     = output.crew_size == 12
    error_message = "crew_size should be the number 12."
  }

  assert {
    condition     = output.oxygen_ok == true
    error_message = "oxygen_ok should be the boolean true."
  }

  assert {
    condition     = output.crew == ["Ilya", "Noor", "Tomas"]
    error_message = "crew should be the list Ilya, Noor, Tomas — in that order."
  }

  assert {
    condition     = output.supplies.water == 400 && output.supplies.seeds == 37
    error_message = "supplies should hold water = 400 and seeds = 37."
  }
}
