# 🛡️ The Gatekeepers of Project 1.9 — don't edit me.

variables {
  colony = {
    name = "Ares Prime"
    site = {
      name      = "Jezero"
      latitude  = 18.4
      longitude = 77.5
    }
  }
  crew = [
    { name = "Ilya", role = "commander" },
    { name = "Noor", role = "botanist" },
    { name = "Tomas", role = "geomancer" },
  ]
}

run "the_beacon_speaks" {
  command = apply

  variables {
    supplies = { water = 400, seeds = 37 }
  }

  assert {
    condition     = length(split("-", random_pet.callsign.id)) == 2
    error_message = "The callsign should be two words, like \"brave-otter\". Got: ${random_pet.callsign.id}"
  }

  assert {
    condition     = local_file.beacon.content == "📡 Ares Prime calling the Order. Callsign ${random_pet.callsign.id}. 3 souls landed at Jezero.\n"
    error_message = "Unexpected beacon message: ${local_file.beacon.content}"
  }

  assert {
    condition     = endswith(local_file.beacon.filename, "out/beacon.txt")
    error_message = "The beacon should be written to out/beacon.txt."
  }

  assert {
    condition     = jsondecode(local_file.manifest.content).colony == "Ares Prime"
    error_message = "The manifest's `colony` should be the colony's name."
  }

  assert {
    condition     = jsondecode(local_file.manifest.content).callsign == random_pet.callsign.id
    error_message = "The manifest's `callsign` should be the callsign."
  }

  assert {
    condition     = jsondecode(local_file.manifest.content).site.elevation == -2600
    error_message = "The site had no elevation, so the manifest should show the default -2600."
  }

  assert {
    condition     = jsondecode(local_file.manifest.content).crew[1].role == "botanist"
    error_message = "The manifest's `crew` should be the crew list, in order."
  }

  assert {
    condition     = jsondecode(local_file.manifest.content).supplies.water == 400
    error_message = "The manifest's `supplies` should be the supplies map."
  }

  assert {
    condition     = output.callsign == random_pet.callsign.id
    error_message = "Output callsign should be the callsign."
  }

  assert {
    condition     = output.beacon == local_file.beacon.content
    error_message = "Output beacon should be the beacon file's content."
  }

  assert {
    condition     = endswith(output.manifest_path, "out/manifest.json")
    error_message = "Output manifest_path should be the manifest's filename."
  }
}

run "supplies_are_optional" {
  command = apply

  assert {
    condition     = length(jsondecode(local_file.manifest.content).supplies) == 0
    error_message = "Without supplies, the manifest should hold an empty supplies map (default = {})."
  }
}
