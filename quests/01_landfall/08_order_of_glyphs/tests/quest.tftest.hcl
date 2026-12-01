# 🛡️ The Gatekeepers of Quest 1.8 — don't edit me.

run "the_beacon_beeps" {
  command = apply

  assert {
    condition     = local_file.beacon.content == "beep... beep... beep...\n"
    error_message = "The beacon should beep three times."
  }

  assert {
    condition     = endswith(output.beacon_file, "out/beacon.txt")
    error_message = "beacon_file should be the beacon's filename."
  }
}
