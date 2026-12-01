# 🛡️ The Gatekeepers of Quest 6.1 — don't edit me.
#
# No `variables` block here on purpose: `terraform test` reads terraform.tfvars
# and *.auto.tfvars from the folder, just like plan and apply do.

run "the_scrolls_answer" {
  command = plan

  assert {
    condition     = output.greeting == "Ares Prime: 3 souls, 2 domes at Jezero."
    error_message = "Expected \"Ares Prime: 3 souls, 2 domes at Jezero.\" — got \"${output.greeting}\"."
  }

  assert {
    condition     = output.coordinates == [18.4, 77.5]
    error_message = "The landing site should be at latitude 18.4, longitude 77.5."
  }
}
