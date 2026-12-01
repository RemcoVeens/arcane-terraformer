# 🛡️ The Gatekeepers of Quest 1.7 — don't edit me.

run "the_echoes_return" {
  command = apply

  assert {
    condition     = endswith(output.report_path, "out/weather.txt")
    error_message = "report_path should be local_file.weather's filename."
  }

  assert {
    condition     = output.report_sha256 == sha256(local_file.weather.content)
    error_message = "report_sha256 should be local_file.weather's content_sha256."
  }

  assert {
    condition     = output.temperature >= -120 && output.temperature <= 20
    error_message = "temperature should be random_integer.temperature's result."
  }

  assert {
    condition     = length(output.airlock_code) == 16
    error_message = "airlock_code should be the 16-character airlock password."
  }
}
