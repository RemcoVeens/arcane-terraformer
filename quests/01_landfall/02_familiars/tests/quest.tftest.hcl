# 🛡️ The Gatekeepers of Quest 1.2 — don't edit me.

run "the_familiars_answer" {
  command = apply

  assert {
    condition     = startswith(local_file.registration.content, "Rover ${random_pet.rover.id}")
    error_message = "The rover should register itself with its random name."
  }
}
