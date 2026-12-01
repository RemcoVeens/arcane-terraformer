# 🛡️ The Gatekeepers of Quest 2.7 — don't edit me.
# (Forgetting the old relay is judged by the Oracle, check.sh.)

run "the_code_is_adopted" {
  command = apply

  assert {
    condition     = random_string.dome_code.result == "R3dD0m3s"
    error_message = "The dome code should be the settlers' code R3dD0m3s, imported — not a fresh random one (${random_string.dome_code.result})."
  }

  assert {
    condition     = local_file.gate.content == "Dome gate code: R3dD0m3s\n"
    error_message = "The gate should show the adopted code. Got: ${local_file.gate.content}"
  }

  assert {
    condition     = local_file.registry.content == "Relay ${random_pet.relay.id} on duty.\n"
    error_message = "The relay registry should not change."
  }
}
