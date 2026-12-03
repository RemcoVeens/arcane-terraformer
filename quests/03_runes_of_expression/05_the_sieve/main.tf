# ⚔️ Quest 3.5 — The Sieve
# 📖 Read: book/src/03_runes_of_expression/05_the_sieve.md
#
# The instruments pour out a long list of readings. Pour it through the sieve:
# `for` expressions reshape, filter and group; the splat [*] plucks one field.
#
# ❌ The ritual already fails: the scribe's by_gas is broken. Run
#    `terraform plan`, read the error — it tells you the fix.

terraform {
  required_version = ">= 1.7"
}

variable "readings" {
  description = "Raw readings from the instruments."
  type = list(object({
    station = string
    gas     = string
    value   = number
  }))
  default = [
    { station = "jezero", gas = "co2", value = 953 },
    { station = "jezero", gas = "o2", value = 1300 },
    { station = "gale", gas = "co2", value = 961 },
    { station = "gale", gas = "ch4", value = 12 },
    { station = "olympus", gas = "co2", value = 940 },
    { station = "olympus", gas = "o2", value = 1500 },
  ]
}

locals {
  # TODO 1: the station of every reading, in order (6 items, duplicates and
  #         all). Use a splat expression, not a for.
  stations = var.readings[*].station

  # TODO 2: a list of "station/gas" labels, e.g. "jezero/co2"
  labels = [for reading in var.readings : "${reading.station}/${reading.gas}"]

  # TODO 3: only the co2 values, as a list of numbers: [953, 961, 940]
  co2_values = [for reading in var.readings : reading.value if reading.gas == "co2"]

  # TODO 4: a MAP from "station/gas" to the value, e.g. "gale/ch4" => 12
  by_key = { for reading in var.readings : "${reading.station}/${reading.gas}" => reading.value }

  # TODO 5: ❌ fix me — every gas should map to the LIST of its values:
  #         { ch4 = [12], co2 = [953, 961, 940], o2 = [1300, 1500] }
  by_gas = { for r in var.readings : r.gas => r.value... }

  # TODO 6: for over a map: gas => how many readings it has (use by_gas)
  readings_per_gas = { for key, value in local.by_gas : key => length(value) }
}
