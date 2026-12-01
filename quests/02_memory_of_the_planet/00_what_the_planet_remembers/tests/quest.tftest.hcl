# 🛡️ The Gatekeepers of Quest 2.0 — don't edit me.

run "the_ritual_casts" {
  command = apply

  assert {
    condition     = local_file.charter.content == "Colony ${random_pet.colony.id}, founded on seed ${random_id.seed.hex}.\n"
    error_message = "The charter should name the colony and its seed."
  }

  assert {
    condition     = length(random_password.vault.result) == 20
    error_message = "The vault password should be 20 characters long."
  }
}
