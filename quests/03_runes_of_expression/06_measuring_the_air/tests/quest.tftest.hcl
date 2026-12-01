# 🛡️ The Gatekeepers of Quest 3.6 — don't edit me.

run "the_air_is_measured" {
  command = plan

  assert {
    condition     = jsonencode(local.fields[0]) == jsonencode(["JZ-01", "co2", "953.5"]) && length(local.fields) == 4
    error_message = "fields should hold 4 split lines, the first being [\"JZ-01\",\"co2\",\"953.5\"]. Got: ${jsonencode(local.fields)}"
  }

  assert {
    condition     = local.gas_list == "CO2, O2"
    error_message = "gas_list should be \"CO2, O2\". Got: ${jsonencode(local.gas_list)}"
  }

  assert {
    condition     = jsonencode(local.co2_values) == jsonencode([953.5, 961, 940.5])
    error_message = "co2_values should be the co2 values as numbers: [953.5,961,940.5]. Got: ${jsonencode(local.co2_values)} (strings show up in quotes)"
  }

  assert {
    condition     = local.peak == 961 && local.lowest == 940.5 && local.total == 2855
    error_message = "Expected peak 961, lowest 940.5, total 2855. Got: ${jsonencode([local.peak, local.lowest, local.total])}"
  }

  assert {
    condition     = local.headline == "CO2: 3 readings, peak 961.0, low 940.5"
    error_message = "headline should be \"CO2: 3 readings, peak 961.0, low 940.5\". Got: ${jsonencode(local.headline)}"
  }

  assert {
    condition     = local.station_title == "JEZERO CRATER NORTH" && jsonencode(local.sensor_numbers) == jsonencode([1, 2, 7, 12])
    error_message = "Expected station_title \"JEZERO CRATER NORTH\" and sensor_numbers [1,2,7,12]. Got: ${jsonencode(local.station_title)} and ${jsonencode(local.sensor_numbers)}"
  }
}

run "other_telemetry" {
  command = plan

  variables {
    raw_lines    = ["HX-100|co2|10", "HX-101|co2|30.5", "HX-102|ar|19"]
    station_name = "hellas"
  }

  assert {
    condition     = local.headline == "CO2: 2 readings, peak 30.5, low 10.0"
    error_message = "With other telemetry the headline should follow: expected \"CO2: 2 readings, peak 30.5, low 10.0\". Got: ${jsonencode(local.headline)}"
  }

  assert {
    condition     = local.gas_list == "CO2, AR" && local.station_title == "HELLAS" && jsonencode(local.sensor_numbers) == jsonencode([100, 101, 102])
    error_message = "Expected gas_list \"CO2, AR\", station_title \"HELLAS\", sensor_numbers [100,101,102]. Got: ${jsonencode([local.gas_list, local.station_title, local.sensor_numbers])}"
  }
}
