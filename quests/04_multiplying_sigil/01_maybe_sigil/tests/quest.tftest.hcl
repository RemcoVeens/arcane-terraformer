# 🛡️ The Gatekeepers of Quest 4.1 — don't edit me.

run "a_calm_season" {
  command = apply

  assert {
    condition     = length(local_file.storm_shield) == 0
    error_message = "Outside storm season there should be no storm shield at all (count = 0)."
  }

  assert {
    condition     = local_file.dome.content == "Dome Alpha. Shield: none\n"
    error_message = "Without a shield the dome should say \"Dome Alpha. Shield: none\\n\". Got: ${local_file.dome.content}"
  }

  assert {
    condition     = output.shield_path == null
    error_message = "Without a shield, shield_path should be null (one() of an empty list is null)."
  }
}

run "storm_season" {
  command = apply

  variables {
    storm_season = true
  }

  assert {
    condition     = length(local_file.storm_shield) == 1
    error_message = "In storm season there should be exactly one storm shield."
  }

  assert {
    condition     = local_file.dome.content == "Dome Alpha. Shield: ${local_file.storm_shield[0].filename}\n"
    error_message = "With a shield the dome should name the shield's filename. Got: ${local_file.dome.content}"
  }

  assert {
    condition     = output.shield_path == local_file.storm_shield[0].filename
    error_message = "In storm season shield_path should be the shield's filename."
  }
}

run "the_storm_passes" {
  command = apply

  assert {
    condition     = length(local_file.storm_shield) == 0
    error_message = "When storm_season goes back to false, the shield should be unmade again."
  }
}
