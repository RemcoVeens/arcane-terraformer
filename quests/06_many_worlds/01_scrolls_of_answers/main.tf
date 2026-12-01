# ⚔️ Quest 6.1 — Scrolls of Answers
# 📖 Read: book/src/06_many_worlds/01_scrolls_of_answers.md
#
# This ritual asks four questions (variables.tf) and none of them has a default.
# Typing the answers with -var every time is for amateurs. Write them on scrolls
# that the Engine reads by itself — and so do the Gatekeepers (look: the test
# file passes no variables at all).
#
# TODO 1: create `terraform.tfvars` in this folder with
#   colony_name = "Ares Prime"
#   crew        = ["Ilya", "Noor", "Tomas"]
#
# TODO 2: create `landing.auto.tfvars` with
#   landing_site = { name = "Jezero", latitude = 18.4, longitude = 77.5 }
#   domes        = 2
#
# Don't touch variables.tf or this file: the answers belong in the scrolls.

terraform {
  required_version = ">= 1.7"
}

output "greeting" {
  value = "${var.colony_name}: ${length(var.crew)} souls, ${var.domes} domes at ${var.landing_site.name}."
}

output "coordinates" {
  value = [var.landing_site.latitude, var.landing_site.longitude]
}
