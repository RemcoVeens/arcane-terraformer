# 🛡️ The Gatekeepers of Quest 7.7 (integration test) — don't edit me.
# Really casts the ritual: slower, but it sees what only exists after apply.

variables {
  colony = "ares-prime"
  domes  = 2
}

run "the_charter_is_written" {
  command = apply

  assert {
    condition     = output.charter == "Charter of ares-prime: 2 domes, mayor ${random_pet.mayor.id}.\n"
    error_message = "Unexpected charter: ${output.charter}"
  }
}
