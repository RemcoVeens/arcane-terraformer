# 🛡️ The Gatekeepers of Quest 2.5 — don't edit me.

run "the_ritual_plans" {
  command = plan

  assert {
    condition     = random_id.colony_seed.byte_length == 8
    error_message = "The colony seed should be 8 bytes long."
  }

  assert {
    condition     = endswith(local_file.core_status.filename, "out/core_status.txt")
    error_message = "The core status should be written to out/core_status.txt."
  }
}
