# 🛡️ The Gatekeepers of Quest 3.0 — don't edit me.

run "the_logs_agree" {
  command = plan

  assert {
    condition     = endswith(local_file.pressure_log.filename, "out/ares-prime-sol-42-pressure.log")
    error_message = "pressure_log should be out/ares-prime-sol-42-pressure.log, got: ${local_file.pressure_log.filename}"
  }

  assert {
    condition     = endswith(local_file.dust_log.filename, "out/ares-prime-sol-42-dust.log")
    error_message = "dust_log should be out/ares-prime-sol-42-dust.log, got: ${local_file.dust_log.filename}"
  }

  assert {
    condition     = endswith(local_file.gas_log.filename, "out/ares-prime-sol-42-gas.log")
    error_message = "gas_log should be out/ares-prime-sol-42-gas.log, got: ${local_file.gas_log.filename} — one copy drifted. That is why we write things once."
  }

  assert {
    condition     = local_file.gas_log.content == "[ARES PRIME · SOL 42] gas log opened\n"
    error_message = "gas_log's content should start with the banner. Got: ${local_file.gas_log.content}"
  }
}

run "the_shorthand_is_defined" {
  command = plan

  variables {
    colony = "Olympus Mons Station"
    sol    = 7
  }

  assert {
    condition     = local.slug == "olympus-mons-station"
    error_message = "local.slug should be the colony name in lowercase with dashes for spaces: expected \"olympus-mons-station\"."
  }

  assert {
    condition     = local.prefix == "olympus-mons-station-sol-7"
    error_message = "local.prefix should be \"<slug>-sol-<sol>\": expected \"olympus-mons-station-sol-7\"."
  }

  assert {
    condition     = local.banner == "[OLYMPUS MONS STATION · SOL 7]"
    error_message = "local.banner should be \"[<COLONY IN CAPITALS> · SOL <sol>]\": expected \"[OLYMPUS MONS STATION · SOL 7]\"."
  }

  assert {
    condition     = endswith(local.log_dir, "/out") && local_file.dust_log.filename == "${local.log_dir}/${local.prefix}-dust.log"
    error_message = "local.log_dir should be \"<path.module>/out\", and the logs should live in it, named <prefix>-<kind>.log."
  }
}
