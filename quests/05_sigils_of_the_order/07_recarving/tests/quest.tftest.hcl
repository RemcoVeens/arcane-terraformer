# 🛡️ The Gatekeepers of Quest 5.7 — don't edit me.
# (The Oracle, check.sh, then verifies that the refactor destroys nothing.)

run "the_habitat_uses_the_sigil" {
  command = apply

  assert {
    condition     = output.habitat_name == module.hab.name
    error_message = "Output habitat_name should read module.hab.name."
  }

  assert {
    condition     = module.hab.habitat_path == "./out/habitat.txt"
    error_message = "The habitat file must stay at exactly the same path, \"./out/habitat.txt\" (out_dir = \"$${path.module}/out\"). Got: \"${module.hab.habitat_path}\""
  }

  assert {
    condition     = startswith(module.hab.name, "hab-")
    error_message = "The habitat's name should still start with \"hab-\". Got: ${module.hab.name}"
  }
}
