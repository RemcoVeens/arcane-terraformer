# 🏗️ Project 3.9 — The Atmosphere Report
# 📖 Read: book/src/03_runes_of_expression/09_project_atmosphere_report.md
#
# Every rune of Chapter 3 in one ritual. The instruments' raw readings come in
# through var.readings; out go two files:
#   out/atmosphere-report.md — for the mages, rendered from a template
#   out/summary.json         — for the machines, encoded with jsonencode
# The book page has the full specification, including the exact report
# layout. The Gatekeepers in tests/ are the contract. When it passes:
# `just play 3` to write a report from play.tfvars.

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

locals {
  # TODO 1: stations — the distinct station names, sorted alphabetically
  summary_path = "${path.module}/out/summary.json"
  report_path  = "${path.module}/out/atmosphere-report.md"
  stations     = sort(distinct(var.readings[*].station))

  # TODO 2: values_by_gas — gas => list of all its values (group with ...)
  values_by_gas = { for r in var.readings : r.gas => r.value... }

  # TODO 3: stats — gas => { count, min, max, avg }, avg = the mean ROUNDED to
  #   two decimals (the book page says why, and how — there is no round()).
  stats = {
    for key, value in local.values_by_gas :
    key => {
      count = length(value)
      min   = min(value...)
      max   = max(value...)
      avg   = tonumber(format("%.2f", sum(value) / length(value)))
    }
  }

  # TODO 4: alerts — a list of { station, gas, value, limit } for every reading
  #   whose value is ABOVE var.thresholds[its gas]. Gases without a threshold
  #   never alert (and must not cause an error).
  alerts = [for r in var.readings : {
    station = r.station,
    gas     = r.gas,
    value   = r.value,
    limit   = var.thresholds[r.gas]
  } if contains(keys(var.thresholds), r.gas) && r.value > var.thresholds[r.gas]]
}

# TODO 5: local_file "report" → out/atmosphere-report.md, rendered from
#   templates/report.md.tftpl (create it!) with the variables
#   colony, sol, stations, stats and alerts.
resource "local_file" "report" {
  filename = local.report_path
  content = templatefile("${path.module}/templates/report.md.tftpl", {
    colony   = var.colony
    sol      = var.sol
    stations = local.stations
    stats    = local.stats
    alerts   = local.alerts
    }
  )
}

# TODO 6: local_file "summary" → out/summary.json, the JSON encoding of
#   { colony, sol, stations, gases = <stats>, alerts }
resource "local_file" "summary" {
  filename = local.summary_path
  content = jsonencode({
    colony   = var.colony
    sol      = var.sol
    stations = local.stations
    gases    = local.stats
    alerts   = local.alerts
  })
}
