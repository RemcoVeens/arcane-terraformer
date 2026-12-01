# 🛡️ The Gatekeepers of Quest 6.2 — don't edit me.
#
# What does the council decide when nobody passes a flag?

variables {
  commander = "Ilya"
}

run "the_council_without_flags" {
  command = plan

  assert {
    condition     = output.world == "dev"
    error_message = "Without flags, world should keep its default \"dev\" (prod.tfvars is not read automatically). Got \"${output.world}\"."
  }

  assert {
    condition     = output.domes == 4
    error_message = "Without flags, *.auto.tfvars beat terraform.tfvars, and the later file (by name) wins: domes should be 4. Got ${output.domes}."
  }

  assert {
    condition     = output.shift == "day"
    error_message = "Without flags, terraform.tfvars beats the default: shift should be \"day\". Got \"${output.shift}\"."
  }
}
