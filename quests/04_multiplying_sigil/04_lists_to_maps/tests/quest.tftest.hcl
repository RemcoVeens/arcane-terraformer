# 🛡️ The Gatekeepers of Quest 4.4 — don't edit me.

run "quarters_for_everyone" {
  command = apply

  assert {
    condition     = keys(local_file.quarters) == ["ilya", "noor", "tomas"]
    error_message = "The quarters should be keyed by crew name: local_file.quarters[\"ilya\"], [\"noor\"], [\"tomas\"]. Got keys: ${jsonencode(keys(local_file.quarters))}"
  }

  assert {
    condition     = local_file.quarters["noor"].content == "noor, botanist, sleeps in tharsis.\n"
    error_message = "noor's quarters should say \"noor, botanist, sleeps in tharsis.\\n\". Got: ${local_file.quarters["noor"].content}"
  }

  assert {
    condition     = endswith(local_file.quarters["tomas"].filename, "out/quarters-tomas.txt")
    error_message = "tomas's quarters should be written to out/quarters-tomas.txt."
  }

  assert {
    condition     = output.dome_rosters == { olympus = ["ilya", "tomas"], tharsis = ["noor"] }
    error_message = "dome_rosters should be { olympus = [\"ilya\", \"tomas\"], tharsis = [\"noor\"] }. Got: ${jsonencode(output.dome_rosters)}"
  }
}

run "the_commander_leaves" {
  command = plan

  # ilya leaves: the roster loses its FIRST entry. Keyed by name, nobody else notices.
  variables {
    crew = [
      { name = "noor", role = "botanist", dome = "tharsis" },
      { name = "tomas", role = "geomancer", dome = "olympus" },
    ]
  }

  assert {
    condition     = keys(local_file.quarters) == ["noor", "tomas"]
    error_message = "Without ilya, the quarters should be [\"noor\", \"tomas\"]."
  }

  assert {
    condition     = local_file.quarters["tomas"].content == "tomas, geomancer, sleeps in olympus.\n"
    error_message = "tomas's quarters should be unchanged."
  }
}
