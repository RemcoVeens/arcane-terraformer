# 🛡️ The Gatekeepers of Quest 2.8 — don't edit me.
# (Your work on the state is judged by the Oracle, check.sh.)

run "the_ritual_plans" {
  command = plan

  assert {
    condition     = endswith(local_file.chronicle.filename, "out/chronicle.txt")
    error_message = "The chronicle should be written to out/chronicle.txt."
  }
}
