# 🛡️ The Gatekeepers of Quest 4.2 — don't edit me.

run "the_named_domes" {
  command = apply

  assert {
    condition     = length(local_file.dome) == 3
    error_message = "There should be one dome per entry of var.domes (3), found ${length(local_file.dome)}."
  }

  assert {
    condition     = local_file.dome["tharsis"].content == "tharsis: room for 80 souls\n"
    error_message = "local_file.dome[\"tharsis\"] should say \"tharsis: room for 80 souls\\n\". Got: ${local_file.dome["tharsis"].content}"
  }

  assert {
    condition     = endswith(local_file.dome["utopia"].filename, "out/dome-utopia.txt")
    error_message = "local_file.dome[\"utopia\"] should be written to out/dome-utopia.txt."
  }

  assert {
    condition     = output.olympus_file == local_file.dome["olympus"].filename
    error_message = "olympus_file should be the filename of local_file.dome[\"olympus\"]."
  }

  assert {
    condition     = output.dome_names == ["olympus", "tharsis", "utopia"]
    error_message = "dome_names should be the list of dome names: [\"olympus\", \"tharsis\", \"utopia\"]."
  }
}

run "beacons_on_the_hills" {
  command = apply

  assert {
    condition     = length(local_file.beacon) == 2
    error_message = "arsia was written down twice but is one hill: there should be 2 beacons, found ${length(local_file.beacon)}."
  }

  assert {
    condition     = local_file.beacon["pavonis"].content == "Beacon on pavonis\n"
    error_message = "local_file.beacon[\"pavonis\"] should say \"Beacon on pavonis\\n\"."
  }

  assert {
    condition     = endswith(local_file.beacon["arsia"].filename, "out/beacon-arsia.txt")
    error_message = "local_file.beacon[\"arsia\"] should be written to out/beacon-arsia.txt."
  }
}

run "a_new_dome" {
  command = plan

  variables {
    domes = { olympus = 120, tharsis = 80, utopia = 40, hellas = 200 }
  }

  assert {
    condition     = local_file.dome["hellas"].content == "hellas: room for 200 souls\n"
    error_message = "Adding hellas to the map should add local_file.dome[\"hellas\"]."
  }
}
