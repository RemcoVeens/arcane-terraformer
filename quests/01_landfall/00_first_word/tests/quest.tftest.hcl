# 🛡️ The Gatekeepers of Quest 1.0 — don't edit me.

run "the_first_word" {
  command = plan

  assert {
    condition     = output.greeting == "Hello, Mars!"
    error_message = "The planet heard \"${output.greeting}\". It is listening for exactly: Hello, Mars!"
  }
}
