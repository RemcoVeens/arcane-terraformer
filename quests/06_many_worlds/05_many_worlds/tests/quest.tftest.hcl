# 🛡️ The Gatekeepers of Quest 6.5 — don't edit me.
#
# `terraform test` can't switch workspaces: it runs in the one you have
# selected, and terraform.workspace says which. So every check here is relative.

run "the_ritual_knows_its_world" {
  command = plan

  assert {
    condition     = output.world == terraform.workspace
    error_message = "world should be terraform.workspace (\"${terraform.workspace}\" right now). Got \"${output.world}\"."
  }

  assert {
    condition     = output.domes == (terraform.workspace == "prod" ? 5 : 1)
    error_message = "In workspace \"${terraform.workspace}\" there should be ${terraform.workspace == "prod" ? 5 : 1} dome(s), not ${output.domes}."
  }

  assert {
    condition     = endswith(local_file.colony.filename, "out/${terraform.workspace}/colony.txt")
    error_message = "Each world needs its own file: out/${terraform.workspace}/colony.txt — got ${local_file.colony.filename}."
  }
}
