# 🛡️ The Gatekeepers of Quest 3.1 — don't edit me.

run "the_alarm_rings" {
  command = plan

  assert {
    condition     = output.header == "Atmosphere watch\n  station: Jezero\n  gases:   3\n"
    error_message = "header should be \"Atmosphere watch\\n  station: Jezero\\n  gases:   3\\n\". Got: ${jsonencode(output.header)}"
  }

  assert {
    condition     = output.status == "Status: ALARM"
    error_message = "With alarm = true, status should be \"Status: ALARM\". Got: ${jsonencode(output.status)}"
  }

  assert {
    condition     = output.manifest == "Station: Jezero\nGases:\n  - CO2\n  - N2\n  - Ar\nStatus: ALARM\n"
    error_message = "manifest should be \"Station: Jezero\\nGases:\\n  - CO2\\n  - N2\\n  - Ar\\nStatus: ALARM\\n\". Got: ${jsonencode(output.manifest)}"
  }
}

run "a_quiet_station" {
  command = plan

  variables {
    station = "Gale"
    gases   = []
    alarm   = false
  }

  assert {
    condition     = output.header == "Atmosphere watch\n  station: Gale\n  gases:   0\n"
    error_message = "header should use the variables (station name, number of gases). Got: ${jsonencode(output.header)}"
  }

  assert {
    condition     = output.status == "Status: calm"
    error_message = "With alarm = false, status should be \"Status: calm\". Got: ${jsonencode(output.status)}"
  }

  assert {
    condition     = output.manifest == "Station: Gale\nGases: none\nStatus: calm\n"
    error_message = "Without gases, manifest should be \"Station: Gale\\nGases: none\\nStatus: calm\\n\". Got: ${jsonencode(output.manifest)}"
  }
}
