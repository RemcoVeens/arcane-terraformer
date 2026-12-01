# 🛡️ The Gatekeepers of Quest 7.3 — this time you may (must!) edit them.
# Read main.tf for the rules: keep every assert and every run name.

run "tuning" {
  command = plan

  assert {
    condition     = output.frequency_mhz == 475
    error_message = "Band 3 should broadcast on 475 MHz, got ${output.frequency_mhz}."
  }

  assert {
    condition     = endswith(output.beacon_path, "out/beacon-olympus.txt")
    error_message = "The beacon file should be out/beacon-olympus.txt, got ${output.beacon_path}."
  }

  assert {
    condition     = can(regex("^OLYMPUS-[0-9a-f]{8}$", output.callsign))
    error_message = "The callsign should be OLYMPUS- and 8 hex digits, got ${output.callsign}."
  }
}

run "the_beacon_speaks" {
  command = plan

  assert {
    condition     = output.beacon == "${output.callsign} broadcasting on 475 MHz\n"
    error_message = "Unexpected beacon message: ${output.beacon}"
  }
}

run "retune" {
  command = plan

  variables {
    band = 5
  }

  assert {
    condition     = output.frequency_mhz == 525
    error_message = "Band 5 should broadcast on 525 MHz, got ${output.frequency_mhz}."
  }

  assert {
    condition     = output.callsign == run.the_beacon_speaks.callsign
    error_message = "Retuning must not change the callsign: it was ${run.the_beacon_speaks.callsign}, now ${output.callsign}."
  }
}
