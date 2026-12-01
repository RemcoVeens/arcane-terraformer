# 🛡️ The Gatekeepers of Quest 5.4 — don't edit me.

run "a_circle_of_domes" {
  command = apply

  assert {
    condition     = keys(module.dome) == ["forge", "hearth", "orchard"]
    error_message = "module.dome should have one instance per dome, keyed by name (for_each = var.domes). Keys: ${jsonencode(keys(module.dome))}"
  }

  assert {
    condition     = output.dome_paths == { forge = "./out/dome-forge.txt", hearth = "./out/dome-hearth.txt", orchard = "./out/dome-orchard.txt" }
    error_message = "dome_paths should map each dome name to its path. Got: ${jsonencode(output.dome_paths)}"
  }

  assert {
    condition     = file(output.dome_paths.hearth) == "⛺ Dome hearth (large): room for 80.\n"
    error_message = "Each dome should get its size from var.domes (each.value.size): hearth is large."
  }

  assert {
    condition     = output.total_capacity == 120
    error_message = "One large (80) and two small (20) domes hold 120 souls. Got: ${output.total_capacity}"
  }

  assert {
    condition     = output.beacon_path == "./out/beacon.txt" && file(output.beacon_path) == "🔆 3 domes stand\n"
    error_message = "With beacon_enabled = true there should be one beacon saying \"3 domes stand\", and beacon_path should be its path."
  }
}

run "a_single_dome_in_the_dark" {
  command = apply

  variables {
    domes          = { cave = { size = "large" } }
    beacon_enabled = false
  }

  assert {
    condition     = length(module.beacon) == 0
    error_message = "With beacon_enabled = false there should be no beacon instance at all (count = 0)."
  }

  assert {
    condition     = output.beacon_path == null
    error_message = "Without a beacon, beacon_path should be null (one() of an empty list)."
  }

  assert {
    condition     = output.total_capacity == 80 && keys(output.dome_paths) == ["cave"]
    error_message = "With one large dome named cave, dome_paths should only hold cave and total_capacity should be 80."
  }
}
