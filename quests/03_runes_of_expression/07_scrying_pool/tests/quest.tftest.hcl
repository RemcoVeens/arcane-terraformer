# 🛡️ The Gatekeepers of Quest 3.7 — don't edit me.

run "the_pool_is_undisturbed" {
  command = plan

  assert {
    condition     = sha256(jsonencode([local.crew_log, local.raw_pressures, local.mystery, local.mixed])) == "3e4bc30264837e113812b7786490adadfc75757e13faf41a3d88de8e4265352f"
    error_message = "The pool's data was changed. Restore it (git checkout the file) — the questions are about exactly that data. Gaze, don't stir."
  }
}
