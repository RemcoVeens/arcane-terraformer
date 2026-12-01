# 🛡️ The Gatekeepers of Quest 6.3 — don't edit me.
#
# `terraform test` never touches your backend: every test keeps its own,
# temporary memory. So moving the state can't break this test — the Oracle
# (check.sh) is the one that looks at where your memory lives.

run "the_founding_stone_is_carved" {
  command = plan

  assert {
    condition     = endswith(local_file.founding_stone.filename, "out/founding_stone.txt")
    error_message = "The founding stone should be written to out/founding_stone.txt."
  }
}
