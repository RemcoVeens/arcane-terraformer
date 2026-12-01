# 🛡️ The Gatekeepers of Project 4.9 — don't edit me.

variables {
  district   = "tharsis-rise"
  population = 150
  domes = {
    olympus = { biome = "alpine", capacity = 120, shielded = true }
    utopia  = { biome = "wetland", capacity = 80 }
  }
}

run "the_district_rises" {
  command = apply

  assert {
    condition     = keys(local_file.dome) == ["olympus", "utopia"]
    error_message = "There should be one dome per entry of var.domes, keyed by name. Got: ${jsonencode(keys(local_file.dome))}"
  }

  assert {
    condition     = local_file.dome["olympus"].content == "olympus: alpine dome for 120 souls, kept by ${random_pet.keeper["olympus"].id}.\n"
    error_message = "Unexpected olympus dome: ${local_file.dome["olympus"].content}"
  }

  assert {
    condition     = endswith(local_file.dome["utopia"].filename, "out/domes/utopia.txt")
    error_message = "The utopia dome should be written to out/domes/utopia.txt."
  }

  assert {
    condition     = length(split("-", random_pet.keeper["utopia"].id)) == 2
    error_message = "A keeper's name should be two words, like \"calm-heron\"."
  }

  assert {
    condition     = length(local_file.shield_generator) == 0
    error_message = "Outside storm season there should be no shield generator."
  }

  assert {
    condition     = output.total_capacity == 200
    error_message = "total_capacity should be 120 + 80 = 200."
  }

  assert {
    condition     = output.keepers == { olympus = random_pet.keeper["olympus"].id, utopia = random_pet.keeper["utopia"].id }
    error_message = "keepers should map each dome to its keeper's name. Got: ${jsonencode(output.keepers)}"
  }

  assert {
    condition     = output.district_map == local_file.district_map.filename && endswith(output.district_map, "out/district.json")
    error_message = "district_map should be the filename of the district map, out/district.json."
  }

  assert {
    condition     = output.shield_generator == null
    error_message = "Without a shield generator, the shield_generator output should be null."
  }
}

run "the_district_map" {
  command = apply

  assert {
    condition     = jsondecode(local_file.district_map.content).district == "tharsis-rise"
    error_message = "The map's `district` should be the district name."
  }

  assert {
    condition     = jsondecode(local_file.district_map.content).population == 150
    error_message = "The map's `population` should be the population."
  }

  assert {
    condition     = jsondecode(local_file.district_map.content).total_capacity == 200
    error_message = "The map's `total_capacity` should be 200."
  }

  assert {
    condition     = jsondecode(local_file.district_map.content).domes.olympus.shielded == true && jsondecode(local_file.district_map.content).domes.utopia.shielded == false
    error_message = "olympus is shielded; utopia gave no `shielded`, so it should default to false."
  }

  assert {
    condition     = jsondecode(local_file.district_map.content).domes.utopia.biome == "wetland" && jsondecode(local_file.district_map.content).domes.utopia.capacity == 80
    error_message = "Each dome in the map should carry its biome and capacity."
  }

  assert {
    condition     = jsondecode(local_file.district_map.content).domes.utopia.keeper == random_pet.keeper["utopia"].id
    error_message = "Each dome in the map should name its keeper."
  }

  assert {
    condition     = jsondecode(local_file.district_map.content).shield_generator == null
    error_message = "Without a shield generator, the map's `shield_generator` should be null."
  }
}

run "storm_season" {
  command = apply

  variables {
    storm_season = true
  }

  assert {
    condition     = length(local_file.shield_generator) == 1
    error_message = "In storm season, with olympus shielded, there should be one shield generator."
  }

  assert {
    condition     = local_file.shield_generator[0].content == "Shielding: olympus\n"
    error_message = "The shield generator should say \"Shielding: olympus\\n\". Got: ${local_file.shield_generator[0].content}"
  }

  assert {
    condition     = output.shield_generator == local_file.shield_generator[0].filename && endswith(output.shield_generator, "out/shield-generator.txt")
    error_message = "In storm season, the shield_generator output should be its filename (out/shield-generator.txt)."
  }

  assert {
    condition     = jsondecode(local_file.district_map.content).shield_generator == local_file.shield_generator[0].filename
    error_message = "The map's `shield_generator` should be the generator's filename."
  }
}

run "many_shields_one_generator" {
  command = plan

  variables {
    storm_season = true
    domes = {
      utopia  = { biome = "wetland", capacity = 80, shielded = true }
      hellas  = { biome = "forest", capacity = 90 }
      olympus = { biome = "alpine", capacity = 120, shielded = true }
    }
  }

  assert {
    condition     = local_file.shield_generator[0].content == "Shielding: olympus, utopia\n"
    error_message = "The shielded domes should be listed sorted, joined with \", \". Got: ${local_file.shield_generator[0].content}"
  }
}

run "a_storm_with_nothing_to_shield" {
  command = plan

  variables {
    storm_season = true
    domes = {
      utopia = { biome = "wetland", capacity = 200 }
    }
  }

  assert {
    condition     = length(local_file.shield_generator) == 0
    error_message = "No dome is shielded: even in storm season, no shield generator."
  }
}

run "null_storm_season_means_calm" {
  command = plan

  variables {
    storm_season = null
  }

  assert {
    condition     = length(local_file.shield_generator) == 0
    error_message = "storm_season = null should mean the default, false."
  }
}

run "a_crowded_district_is_an_omen" {
  command = apply

  variables {
    population = 190 # fits in 200, but more than 90% full
  }

  expect_failures = [check.elbow_room]

  assert {
    condition     = jsondecode(local_file.district_map.content).population == 190
    error_message = "A crowded district is only an omen: the map should still be written."
  }
}

run "an_overcrowded_district_is_refused" {
  command = plan

  variables {
    population = 201
  }

  expect_failures = [local_file.district_map, check.elbow_room]
}

run "an_empty_district_is_refused" {
  command = plan
  variables {
    domes = {}
  }
  expect_failures = [var.domes]
}

run "a_lava_dome_is_refused" {
  command = plan
  variables {
    domes = { inferno = { biome = "lava", capacity = 10 } }
  }
  expect_failures = [var.domes]
}

run "a_huge_dome_is_refused" {
  command = plan
  variables {
    domes = { titan = { biome = "desert", capacity = 501 } }
  }
  expect_failures = [var.domes]
}

run "a_fractional_dome_is_refused" {
  command = plan
  variables {
    domes = { half = { biome = "desert", capacity = 10.5 } }
  }
  expect_failures = [var.domes]
}

run "a_bad_district_name_is_refused" {
  command = plan
  variables {
    district = "Tharsis Rise"
  }
  expect_failures = [var.district]
}

run "a_negative_population_is_refused" {
  command = plan
  variables {
    population = -1
  }
  expect_failures = [var.population]
}
