# 🛡️ The Gatekeepers of Quest 3.4 — don't edit me.
#
# Values are compared as JSON, so a list and a tuple with the same items
# count as equal — the Gatekeepers care about the contents, not the shape name.

run "the_dust_is_sorted" {
  command = plan

  assert {
    condition     = jsonencode(local.all_gases) == jsonencode(["co2", "n2", "ar", "co2", "o2", "co2"])
    error_message = "all_gases should be jezero_gases followed by gale_gases. Got: ${jsonencode(local.all_gases)}"
  }

  assert {
    condition     = jsonencode(local.unique_gases) == jsonencode(["co2", "n2", "ar", "o2"]) && local.gas_count == 4
    error_message = "unique_gases should be [\"co2\",\"n2\",\"ar\",\"o2\"] and gas_count 4. Got: ${jsonencode(local.unique_gases)} and ${jsonencode(local.gas_count)}"
  }

  assert {
    condition     = jsonencode(local.stations) == jsonencode(["gale", "jezero", "olympus"]) && jsonencode(local.all_sensors) == jsonencode(["g-1", "j-1", "j-2"])
    error_message = "stations should be the keys of sensors_by_station (maps sort their keys: gale, jezero, olympus) and all_sensors one flat list [\"g-1\",\"j-1\",\"j-2\"]. Got: ${jsonencode(local.stations)} and ${jsonencode(local.all_sensors)}"
  }

  assert {
    condition     = jsonencode(local.calibration) == jsonencode({ ar = 0.98, co2 = 1.02, n2 = 1, o2 = 1 })
    error_message = "calibration should merge both maps, the field values winning: {ar = 0.98, co2 = 1.02, n2 = 1, o2 = 1}. Got: ${jsonencode(local.calibration)}"
  }

  assert {
    condition     = local.argon_factor == 0.98 && local.xenon_factor == 1 && local.measures_methane == false
    error_message = "Expected argon_factor 0.98, xenon_factor 1 (the default) and measures_methane false. Got: ${jsonencode([local.argon_factor, local.xenon_factor, local.measures_methane])}"
  }

  assert {
    condition     = jsonencode(local.elevation_of) == jsonencode({ gale = -4500, jezero = -2600, olympus = 21000 })
    error_message = "elevation_of should pair station_names with station_elevations. Got: ${jsonencode(local.elevation_of)}"
  }

  assert {
    condition     = local.gale_last_report == "never" && local.olympus_last_report == "unknown" && local.olympus_has_sensor == false
    error_message = "Expected gale_last_report \"never\", olympus_last_report \"unknown\" and olympus_has_sensor false. Got: ${jsonencode([local.gale_last_report, local.olympus_last_report, local.olympus_has_sensor])}"
  }
}
