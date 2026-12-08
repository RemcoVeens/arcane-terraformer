# TODO 7: four outputs
#   stats        — the per-gas statistics (local.stats)
#   alert_count  — how many alerts there are
#   report_path  — the report's filename
#   summary_path — the summary's filename

output "stats" {
  value = { for key, value in local.stats : key => value }
}

output "alert_count" {
  value = length([for a in local.alerts : a])
}

output "report_path" {
  value = local.report_path
}

output "summary_path" {
  value = local.summary_path
}
