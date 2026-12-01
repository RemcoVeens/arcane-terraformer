# Used by `just play 3`. Change it — add a station, lower a threshold, watch the report change.
colony = "Ares Prime"
sol    = 137

readings = [
  { station = "jezero", gas = "co2", value = 951 },
  { station = "jezero", gas = "o2", value = 1310 },
  { station = "jezero", gas = "ar", value = 19 },
  { station = "gale", gas = "co2", value = 958 },
  { station = "gale", gas = "o2", value = 1490 },
  { station = "gale", gas = "ch4", value = 12 },
  { station = "olympus", gas = "co2", value = 964 },
  { station = "olympus", gas = "o2", value = 1405 },
  { station = "olympus", gas = "ar", value = 21 },
  { station = "hellas", gas = "co2", value = 947 },
  { station = "hellas", gas = "ch4", value = 41 },
]

thresholds = {
  co2 = 960
  o2  = 1450
  ch4 = 30
}
