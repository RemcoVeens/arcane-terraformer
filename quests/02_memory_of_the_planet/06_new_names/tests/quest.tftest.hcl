# 🛡️ The Gatekeepers of Quest 2.6 — don't edit me.
# (The refactor itself is judged by the Oracle, check.sh.)

run "the_new_ritual_works" {
  command = apply

  assert {
    condition     = local_file.dome["north"].content == "North dome, kept by ${random_pet.keeper["north"].id}\n"
    error_message = "The north dome should be kept by the north keeper."
  }

  assert {
    condition     = endswith(local_file.dome["south"].filename, "out/domes/south.txt")
    error_message = "The south dome should live at out/domes/south.txt."
  }

  assert {
    condition     = terraform_data.beacon.output == "beacon of the domes"
    error_message = "The beacon's input should not change."
  }
}
