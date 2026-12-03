# ⚔️ Quest 3.6 — Measuring the Air
# 📖 Read: book/src/03_runes_of_expression/06_measuring_the_air.md
#
# The telemetry arrives as plain text lines, "SENSOR|gas|value". Take them
# apart, measure them, and write a headline the colony can read.
# Try every function in `terraform console` first.

terraform {
  required_version = ">= 1.7"
}

variable "raw_lines" {
  description = "Telemetry lines: SENSOR|gas|value"
  type        = list(string)
  default = [
    "JZ-01|co2|953.5",
    "JZ-02|o2|1300",
    "GL-07|co2|961",
    "OL-12|co2|940.5",
  ]
}

variable "station_name" {
  type    = string
  default = "jezero_crater_north"
}

locals {
  # TODO 1: each line split on "|" — a list of 3-element lists:
  #         [["JZ-01", "co2", "953.5"], ...]
  fields = [for line in var.raw_lines : split("|", line)]

  # TODO 2: the distinct gas names in CAPITALS, joined with ", "  → "CO2, O2"
  gas_list = join(", ", distinct([for f in local.fields : upper(f[1])]))

  # TODO 3: the co2 values as NUMBERS (they're strings now): [953.5, 961, 940.5]
  co2_values = [for f in local.fields : tonumber(f[2]) if upper(f[1]) == "CO2"]

  # TODO 4: ❌ the scribe wrote these two, and the Engine rejects them.
  #         The functions are right; the way the list is passed is not.
  #         (While co2_values is still null, the Engine complains about the
  #         null. Do TODO 1–3 first, then read what it says.)
  peak   = max(local.co2_values...)
  lowest = min(local.co2_values...)

  # TODO 5: the sum of the co2 values
  total = sum(local.co2_values)

  # TODO 6: with format(), using the count, peak and lowest of co2_values:
  #         "CO2: 3 readings, peak 961.0, low 940.5"
  headline = format("CO2: %.0f readings, peak %.1f, low %.1f", length(local.co2_values), local.peak, local.lowest)

  # TODO 7: station_name with "_" replaced by spaces, in capitals → "JEZERO CRATER NORTH"
  station_title = replace(upper(var.station_name), "_", " ")

  # TODO 8: the number part of each sensor id, as numbers: [1, 2, 7, 12]
  #         Pull the digits out with regex(), then convert.
  sensor_numbers = [for f in local.fields : tonumber(regex("[0-9]+", f[0]))]
}
