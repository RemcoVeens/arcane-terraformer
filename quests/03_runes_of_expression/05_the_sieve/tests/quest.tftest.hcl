# 🛡️ The Gatekeepers of Quest 3.5 — don't edit me.
#
# Values are compared as JSON, so a list and a tuple with the same items
# count as equal.

run "through_the_sieve" {
  command = plan

  assert {
    condition     = jsonencode(local.stations) == jsonencode(["jezero", "jezero", "gale", "gale", "olympus", "olympus"])
    error_message = "stations should be var.readings[*].station. Got: ${jsonencode(local.stations)}"
  }

  assert {
    condition     = jsonencode(local.labels) == jsonencode(["jezero/co2", "jezero/o2", "gale/co2", "gale/ch4", "olympus/co2", "olympus/o2"])
    error_message = "labels should be \"station/gas\" for every reading, in order. Got: ${jsonencode(local.labels)}"
  }

  assert {
    condition     = jsonencode(local.co2_values) == jsonencode([953, 961, 940])
    error_message = "co2_values should hold only the values of the co2 readings: [953,961,940]. Got: ${jsonencode(local.co2_values)}"
  }

  assert {
    condition     = jsonencode(local.by_key) == jsonencode({ "gale/ch4" = 12, "gale/co2" = 961, "jezero/co2" = 953, "jezero/o2" = 1300, "olympus/co2" = 940, "olympus/o2" = 1500 })
    error_message = "by_key should be a map from \"station/gas\" to value. Got: ${jsonencode(local.by_key)}"
  }

  assert {
    condition     = jsonencode(local.by_gas) == jsonencode({ ch4 = [12], co2 = [953, 961, 940], o2 = [1300, 1500] })
    error_message = "by_gas should group the values per gas: {ch4 = [12], co2 = [953, 961, 940], o2 = [1300, 1500]}. Got: ${jsonencode(local.by_gas)}"
  }

  assert {
    condition     = jsonencode(local.readings_per_gas) == jsonencode({ ch4 = 1, co2 = 3, o2 = 2 })
    error_message = "readings_per_gas should be {ch4 = 1, co2 = 3, o2 = 2}. Got: ${jsonencode(local.readings_per_gas)}"
  }
}

run "the_sieve_follows_the_data" {
  command = plan

  variables {
    readings = [
      { station = "hellas", gas = "ar", value = 19 },
      { station = "elysium", gas = "ar", value = 21 },
    ]
  }

  assert {
    condition     = jsonencode(local.by_gas) == jsonencode({ ar = [19, 21] }) && jsonencode(local.co2_values) == "[]"
    error_message = "With two argon readings, by_gas should be {ar = [19, 21]} and co2_values empty. Got: ${jsonencode(local.by_gas)} and ${jsonencode(local.co2_values)}"
  }
}
