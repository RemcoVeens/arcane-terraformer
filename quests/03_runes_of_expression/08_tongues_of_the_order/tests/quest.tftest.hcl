# 🛡️ The Gatekeepers of Quest 3.8 — don't edit me.

run "the_tongues_agree" {
  command = plan

  assert {
    condition     = output.co2_offset == -1.5
    error_message = "co2_offset should be read from data/calibration.json: -1.5. Got: ${jsonencode(output.co2_offset)}"
  }

  assert {
    condition     = jsondecode(local_file.station_json.content).motto == "Breathe \"slowly\", mage"
    error_message = "station.json should hold the motto, quotes and all."
  }

  assert {
    condition     = jsonencode(jsondecode(local_file.station_json.content)) == jsonencode({ station = "Jezero", motto = "Breathe \"slowly\", mage", gases = ["co2", "o2"], maintainers = ["Noor", "Sana"] })
    error_message = "station.json should be the JSON encoding of station_doc: station, motto, gases [\"co2\",\"o2\"] and maintainers. Got: ${local_file.station_json.content}"
  }

  assert {
    condition     = endswith(local_file.station_yaml.filename, "out/station.yaml")
    error_message = "station_yaml should be written to out/station.yaml."
  }

  assert {
    condition     = jsonencode(yamldecode(local_file.station_yaml.content)) == jsonencode(jsondecode(local_file.station_json.content))
    error_message = "station.yaml should say exactly what station.json says, in YAML. Got:\n${local_file.station_yaml.content}"
  }
}

run "any_motto_survives" {
  command = plan

  variables {
    motto = "Line one\nline two: \\ \"quoted\" {braces}"
  }

  assert {
    condition     = jsondecode(local_file.station_json.content).motto == "Line one\nline two: \\ \"quoted\" {braces}" && yamldecode(local_file.station_yaml.content).motto == "Line one\nline two: \\ \"quoted\" {braces}"
    error_message = "Newlines, backslashes, quotes and braces in the motto must survive the trip through JSON and YAML."
  }
}
