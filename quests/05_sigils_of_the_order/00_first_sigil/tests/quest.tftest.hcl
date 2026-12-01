# 🛡️ The Gatekeepers of Quest 5.0 — don't edit me.

run "the_sigil_is_invoked" {
  command = apply

  assert {
    condition     = module.alpha.path == "./out/alpha.habitat"
    error_message = "module.alpha should be called with name = \"alpha\" and out_dir = \"$${path.module}/out\". Its habitat landed at: ${module.alpha.path}"
  }

  assert {
    condition     = module.beta.path == "./out/beta.habitat"
    error_message = "module.beta should be called with name = \"beta\" and out_dir = \"$${path.module}/out\". Its habitat landed at: ${module.beta.path}"
  }

  assert {
    condition     = output.alpha_path == module.alpha.path
    error_message = "Output alpha_path should be module.alpha.path."
  }

  assert {
    condition     = output.beta_path == module.beta.path
    error_message = "Output beta_path should be module.beta.path."
  }
}
