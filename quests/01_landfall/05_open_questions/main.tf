# ⚔️ Quest 1.5 — Open Questions
# 📖 Read: book/src/01_landfall/05_open_questions.md
#
# ❌ This ritual refers to three variables that don't exist yet.
# Declare them in variables.tf. This file is already done.

output "banner" {
  value = "${var.colony_name} — ${var.motto}"
}

output "crew_size" {
  value = var.crew_size
}

output "daily_rations" {
  value = var.crew_size * 3
}
