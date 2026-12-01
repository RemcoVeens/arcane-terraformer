# 🛡️ The Gatekeepers of Quest 1.3 — don't edit me.

run "the_log_exists" {
  command = apply

  assert {
    condition     = local_file.landing_log.content == "Day 1: the Order has landed on Mars.\n"
    error_message = "landing_log has the wrong content (did you forget the \\n at the end?)."
  }

  assert {
    condition     = endswith(local_file.landing_log.filename, "out/landing.log")
    error_message = "landing_log should be written to out/landing.log inside the quest folder."
  }

  assert {
    condition     = local_file.landing_log.file_permission == "0640"
    error_message = "landing_log should have file_permission \"0640\"."
  }

  assert {
    condition     = local_file.notice.content == "Log kept at ${local_file.landing_log.filename}"
    error_message = "notice should say \"Log kept at <landing_log's filename>\"."
  }

  assert {
    condition     = endswith(local_file.notice.filename, "out/notice.txt")
    error_message = "notice should be written to out/notice.txt."
  }
}
