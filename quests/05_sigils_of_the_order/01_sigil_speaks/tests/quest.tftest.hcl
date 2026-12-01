# 🛡️ The Gatekeepers of Quest 5.1 — don't edit me.

run "the_greenhouses_grow" {
  command = apply

  assert {
    condition     = output.eden_yield == 200
    error_message = "Eden (200 m², 2 crops) should yield 200 kg a sol. Got: ${output.eden_yield}"
  }

  assert {
    condition     = output.sprout_yield == 50
    error_message = "Sprout passed only name and out_dir, so it should use the defaults (100 m², [\"potato\"]) and yield 50 kg. Got: ${output.sprout_yield}"
  }

  assert {
    condition     = output.greenhouse_paths == ["./out/eden.greenhouse", "./out/sprout.greenhouse"]
    error_message = "The module's `path` output should be local_file.greenhouse's filename. Got: ${jsonencode(output.greenhouse_paths)}"
  }
}

# This run tests the sigil on its own, as if it were the root module
# (more about that in Chapter 7). Its outputs become `output.*` here.
run "the_sigil_is_self_describing" {
  command = plan

  module {
    source = "./modules/greenhouse"
  }

  variables {
    name    = "Probe"
    out_dir = "probe"
  }

  assert {
    condition     = output.daily_yield_kg == 50
    error_message = "Called with only name and out_dir, the sigil should use its defaults and yield 50 kg."
  }

  assert {
    condition     = output.path == "probe/probe.greenhouse"
    error_message = "The sigil's `path` output should be the greenhouse file's filename. Got: ${output.path}"
  }
}
