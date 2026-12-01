# ⚔️ Quest 7.6 — The Setup Ritual
# 📖 Read: book/src/07_gatekeepers_craft/06_setup_ritual.md
#
# This ritual is correct — don't change it. It reads a survey file written by
# the scouts (JSON, see below) and picks where to build:
#
#   {"sites": [{"name": "jezero", "water": 40, "radiation": 3}, ...]}
#
#   - safe_sites: the names of the sites with radiation <= max_radiation,
#                 in the order of the survey;
#   - best_site:  the safe site with the most water, or "none" if no site is safe.
#
# A test can't count on a survey lying around. Your Gatekeepers must make one
# first, with a helper module: tests/setup/main.tf. Then tests/survey.tftest.hcl
# runs that module, and hands the file it wrote to this ritual.

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "survey_path" {
  description = "Path to the scouts' survey JSON file."
  type        = string
}

variable "max_radiation" {
  description = "The most radiation a site may have and still be safe."
  type        = number
  default     = 5
}

data "local_file" "survey" {
  filename = var.survey_path
}

locals {
  sites = jsondecode(data.local_file.survey.content).sites
  safe  = [for s in local.sites : s if s.radiation <= var.max_radiation]

  most_water = length(local.safe) == 0 ? null : max([for s in local.sites : s.water]...)
  best       = length(local.safe) == 0 ? "none" : [for s in local.sites : s.name if s.water == local.most_water][0]
}

output "safe_sites" {
  value = [for s in local.safe : s.name]
}

output "best_site" {
  value = local.best
}
