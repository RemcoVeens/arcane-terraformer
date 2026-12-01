# ⚔️ Quest 6.0 — Reading the Sky
# 📖 Read: book/src/06_many_worlds/00_reading_the_sky.md
#
# Long before you landed, the orbiter Hesperus surveyed the planet and left its
# findings in survey/sites.json. That file is not yours: the ritual must READ
# it, never own it. (Open it — it's plain JSON.)

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

# TODO 1: a DATA source of type `local_file`, named `survey`, that reads
#         "${path.module}/survey/sites.json"


locals {
  # TODO 2: decode the survey's content (jsondecode) instead of this empty object
  survey = {}
}

# TODO 3: a resource `local_file` named `landing_orders`, written to out/landing_orders.txt,
#         with exactly this content (one line, ending in a newline):
#   Land at <recommended site>. Survey by <surveyed_by>.


output "recommended" {
  # TODO 4: the survey's recommended site
  value = "TODO"
}

output "site_count" {
  # TODO 5: how many sites were surveyed
  value = 0
}
