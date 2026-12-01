# 🛡️ The Gatekeepers of Project 3.9 — don't edit me.

variables {
  sol = 42
  readings = [
    { station = "jezero", gas = "co2", value = 940 },
    { station = "jezero", gas = "o2", value = 1300 },
    { station = "gale", gas = "co2", value = 955 },
    { station = "gale", gas = "o2", value = 1500 },
    { station = "gale", gas = "ch4", value = 12 },
    { station = "olympus", gas = "co2", value = 963 },
    { station = "olympus", gas = "o2", value = 1400 },
    { station = "jezero", gas = "co2", value = 948 },
  ]
}

run "the_report_is_written" {
  command = plan

  variables {
    thresholds = { co2 = 960, o2 = 1450, xe = 1 }
  }

  assert {
    condition     = jsonencode(output.stats.co2) == jsonencode({ avg = 951.5, count = 4, max = 963, min = 940 })
    error_message = "stats.co2 should be { count = 4, min = 940, max = 963, avg = 951.5 }. Got: ${jsonencode(output.stats.co2)}"
  }

  assert {
    condition     = jsonencode(keys(output.stats)) == jsonencode(["ch4", "co2", "o2"]) && output.stats.ch4.count == 1 && output.stats.o2.avg == 1400
    error_message = "stats should have one entry per measured gas (ch4, co2, o2); ch4 has 1 reading, o2 averages 1400. Got: ${jsonencode(output.stats)}"
  }

  assert {
    condition     = output.alert_count == 2
    error_message = "Two readings are above their threshold (gale o2 1500 > 1450, olympus co2 963 > 960). Got alert_count = ${jsonencode(output.alert_count)}"
  }

  assert {
    condition     = jsonencode(jsondecode(local_file.summary.content).alerts) == jsonencode([{ gas = "o2", limit = 1450, station = "gale", value = 1500 }, { gas = "co2", limit = 960, station = "olympus", value = 963 }])
    error_message = "summary.json's alerts should be [{station, gas, value, limit}, …] in reading order. Got: ${jsonencode(jsondecode(local_file.summary.content).alerts)}"
  }

  assert {
    condition     = jsondecode(local_file.summary.content).colony == "Ares Prime" && jsondecode(local_file.summary.content).sol == 42 && jsonencode(jsondecode(local_file.summary.content).stations) == jsonencode(["gale", "jezero", "olympus"]) && jsondecode(local_file.summary.content).gases.co2.avg == 951.5
    error_message = "summary.json should hold colony, sol, stations (sorted, distinct) and gases (the stats). Got: ${local_file.summary.content}"
  }

  assert {
    condition = jsonencode(compact(split("\n", local_file.report.content))) == jsonencode([
      "# Atmosphere Report — Ares Prime, sol 42",
      "Stations: gale, jezero, olympus",
      "## Gases",
      "- CH4: avg 12.00 · min 12 · max 12 · 1 reading",
      "- CO2: avg 951.50 · min 940 · max 963 · 4 readings",
      "- O2: avg 1400.00 · min 1300 · max 1500 · 3 readings",
      "## Alerts",
      "- ⚠️ gale: O2 at 1500 (limit 1450)",
      "- ⚠️ olympus: CO2 at 963 (limit 960)",
    ])
    error_message = "The report's lines (ignoring blank ones) don't match the specification on the book page. Got:\n${local_file.report.content}"
  }

  assert {
    condition     = startswith(local_file.report.content, "# ") && endswith(local_file.report.content, ")\n") && !strcontains(local_file.report.content, "\n\n\n") && !strcontains(local_file.report.content, " \n")
    error_message = "The report should start with its title, end with a single newline, never have two blank lines in a row, and have no trailing spaces. Strip markers (~) are your friends. Got (JSON-encoded): ${jsonencode(local_file.report.content)}"
  }

  assert {
    condition     = endswith(output.report_path, "out/atmosphere-report.md") && endswith(output.summary_path, "out/summary.json")
    error_message = "report_path and summary_path should be the filenames of out/atmosphere-report.md and out/summary.json."
  }
}

run "all_clear" {
  command = plan

  assert {
    condition     = output.alert_count == 0 && jsonencode(jsondecode(local_file.summary.content).alerts) == "[]"
    error_message = "Without thresholds there are no alerts: alert_count 0 and an empty alerts list in summary.json."
  }

  assert {
    condition     = endswith(local_file.report.content, "## Alerts\n\nAll clear. The air holds.\n")
    error_message = "Without alerts, the report should end with \"## Alerts\", a blank line, and \"All clear. The air holds.\". Got (JSON-encoded): ${jsonencode(local_file.report.content)}"
  }
}

run "averages_are_rounded" {
  # A real apply: some numbers only cause trouble when the files are written.
  command = apply

  variables {
    readings = [
      { station = "hellas", gas = "co2", value = 1 },
      { station = "hellas", gas = "co2", value = 1 },
      { station = "hellas", gas = "co2", value = 2 },
    ]
  }

  assert {
    condition     = output.stats.co2.avg == 1.33 && jsondecode(local_file.summary.content).gases.co2.avg == 1.33
    error_message = "The mean of 1, 1 and 2 is 1.3333… — avg should be rounded to two decimals: 1.33. Got: ${jsonencode(output.stats.co2.avg)}"
  }

  assert {
    condition     = strcontains(local_file.report.content, "- CO2: avg 1.33 · min 1 · max 2 · 3 readings\n")
    error_message = "The report should show the rounded average with two decimals. Got:\n${local_file.report.content}"
  }
}
