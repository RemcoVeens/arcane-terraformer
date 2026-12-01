# 🛡️ The Gatekeepers of Quest 6.6 — don't edit me.
#
# These runs READ the orbital stack's real state (orbital/terraform.tfstate),
# so cast the orbital stack before calling the Gatekeepers.

run "the_orbit_answers" {
  command = plan

  assert {
    condition     = startswith(output.station, "station-")
    error_message = "station should be the orbital stack's station_name (like \"station-otter\"). Got \"${output.station}\"."
  }

  assert {
    condition     = output.frequency == 1420
    error_message = "frequency should be the orbital stack's relay_frequency_mhz (1420). Got ${output.frequency}."
  }

  assert {
    condition     = output.station == data.terraform_remote_state.orbital.outputs.station_name
    error_message = "station should come from data.terraform_remote_state.orbital — not be typed in."
  }

  assert {
    condition     = local_file.uplink.content == "Uplink to ${output.station} on 1420 MHz, docking at D-7.\n"
    error_message = "Unexpected uplink message: \"${local_file.uplink.content}\""
  }

  assert {
    condition     = endswith(local_file.uplink.filename, "out/uplink.txt")
    error_message = "The uplink should be written to out/uplink.txt."
  }
}
