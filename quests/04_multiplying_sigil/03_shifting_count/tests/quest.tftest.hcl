# 🛡️ The Gatekeepers of Quest 4.3 — don't edit me.
# (They only check that the domes stand. The Oracle, check.sh, checks the refactor.)

run "three_domes_stand" {
  command = apply

  assert {
    condition     = length(local_file.dome) == 3
    error_message = "There should be three domes, found ${length(local_file.dome)}."
  }

  assert {
    condition     = contains([for d in local_file.dome : d.content], "Dome tharsis stands.\n")
    error_message = "One of the domes should say \"Dome tharsis stands.\\n\" — keep the content the same."
  }

  assert {
    condition     = alltrue([for d in local_file.dome : endswith(d.filename, "out/${trimsuffix(trimprefix(d.content, "Dome "), " stands.\n")}.txt")])
    error_message = "Each dome should still be written to out/<name>.txt — keep the filename the same."
  }

  assert {
    condition     = length(output.dome_files) == 3
    error_message = "dome_files should list the three domes' filenames."
  }
}

run "tharsis_is_abandoned" {
  command = apply

  variables {
    domes = ["olympus", "utopia"]
  }

  assert {
    condition     = length(local_file.dome) == 2
    error_message = "Without tharsis there should be two domes left."
  }
}
