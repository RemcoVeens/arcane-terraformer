# 🛡️ The Gatekeepers of Quest 1.4 — don't edit me.

run "the_ritual_plans" {
  command = plan

  assert {
    condition     = random_pet.expedition.length == 3
    error_message = "The expedition name should have three words."
  }
}
