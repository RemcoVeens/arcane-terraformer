# 🛡️ The Gatekeepers of Quest 1.6 — don't edit me.

variables {
  crew     = ["Ilya", "Noor", "Tomas"]
  supplies = { water = 400, seeds = 37 }
  landing_site = {
    name      = "Jezero"
    latitude  = 18.4
    longitude = 77.5
    elevation = -2500
  }
}

run "a_full_answer" {
  command = plan

  assert {
    condition     = output.crew_count == 3
    error_message = "Three crew members were given."
  }

  assert {
    condition     = output.site == "Jezero (18.4, 77.5) at -2500 m"
    error_message = "Unexpected site: ${output.site}"
  }
}

run "names_count_once" {
  command = plan

  variables {
    crew = ["Ilya", "Noor", "Ilya", "Tomas", "Noor"]
  }

  assert {
    condition     = output.crew_count == 3
    error_message = "Duplicated names should disappear: crew should be a set of strings."
  }
}

run "supplies_are_numbers" {
  command = plan

  variables {
    supplies = { water = "400", seeds = "37" }
  }

  assert {
    condition     = output.water == 400
    error_message = "\"400\" should be converted to the number 400: supplies should be a map of numbers."
  }
}

run "elevation_is_optional" {
  command = plan

  variables {
    landing_site = {
      name      = "Gale"
      latitude  = -5.4
      longitude = 137.8
    }
  }

  assert {
    condition     = output.site == "Gale (-5.4, 137.8) at -2600 m"
    error_message = "Without an elevation, it should default to -2600. Use optional(number, -2600)."
  }
}
