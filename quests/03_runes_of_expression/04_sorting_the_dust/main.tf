# ⚔️ Quest 3.4 — Sorting the Dust
# 📖 Read: book/src/03_runes_of_expression/04_sorting_the_dust.md
#
# The stations' records arrive as a heap of lists and maps. Sort them with the
# Engine's collection functions — one function (sometimes two) per TODO.
# Never type a result by hand: derive every value from the data below.
#
# Explore as you go:  terraform console   →   > local.all_gases

terraform {
  required_version = ">= 1.7"
}

# ── The heap (don't change it) ──────────────────────────────────────────────
locals {
  jezero_gases = ["co2", "n2", "ar"]
  gale_gases   = ["co2", "o2", "co2"]

  sensors_by_station = {
    jezero  = ["j-1", "j-2"]
    gale    = ["g-1"]
    olympus = []
  }

  base_calibration  = { co2 = 1.0, n2 = 1.0, o2 = 1.0 }
  field_calibration = { co2 = 1.02, ar = 0.98 }

  station_names      = ["jezero", "gale", "olympus"]
  station_elevations = [-2600, -4500, 21000]

  last_report = { jezero = "sol 41", gale = null }
}

# ── Your sorting ────────────────────────────────────────────────────────────
locals {
  # TODO 1: both stations' gas lists joined into one list (6 items)
  all_gases = null
  # TODO 2: all_gases without the duplicates (first occurrence wins)
  unique_gases = null
  # TODO 3: how many unique gases?
  gas_count = null

  # TODO 4: the names of the stations in sensors_by_station
  stations = null
  # TODO 5: every sensor of every station, in ONE flat list of strings
  all_sensors = null

  # TODO 6: base_calibration, overruled by field_calibration where both have a gas
  calibration = null
  # TODO 7: the calibration factor for "ar" — and for "xe", which has none:
  #         then the factor is 1. Use the same function for both.
  argon_factor = null
  xenon_factor = null
  # TODO 8: true if unique_gases contains "ch4"
  measures_methane = null

  # TODO 9: a map from station name to elevation, built from the two lists
  elevation_of = null

  # TODO 10: Gale's last report — or "never" when it is null
  gale_last_report = null
  # TODO 11: Olympus's last report — it has no key at all in last_report, so
  #          reading it is an *error*. Turn that error into "unknown".
  olympus_last_report = null
  # TODO 12: true if Olympus has a first sensor (sensors_by_station.olympus[0]
  #          can be evaluated without error), false otherwise
  olympus_has_sensor = null
}
