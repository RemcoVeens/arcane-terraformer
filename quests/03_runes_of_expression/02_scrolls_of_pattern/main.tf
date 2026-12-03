# ⚔️ Quest 3.2 — Scrolls of Pattern
# 📖 Read: book/src/03_runes_of_expression/02_scrolls_of_pattern.md
#
# Every sol, each station posts a bulletin. The text is too long to live
# inside a .tf file, so it gets its own scroll: a template file.
#
# TODO 1: create the file templates/bulletin.tftpl. Given the template
#   variables station, sol and readings, it renders exactly:
#
#   === Bulletin of Jezero, sol 42 ===
#   AR: 19
#   CO2: 953
#   O2: 1.4
#   === end of bulletin ===
#
#   - one line per reading, gas name in capitals (the order is the map's own
#     order: alphabetical by key);
#   - every line ends with a newline, and there are no empty lines.
#
# TODO 2: make local_file.bulletin's content the rendered template, passing
#   it the three variables below. (The Gatekeepers also render your template
#   directly with other values: don't hard-code anything in it.)

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "station" {
  type    = string
  default = "Jezero"
}

variable "sol" {
  type    = number
  default = 42
}

variable "readings" {
  type    = map(number)
  default = { co2 = 953, o2 = 1.4, ar = 19 }
}

resource "local_file" "bulletin" {
  filename = "${path.module}/out/bulletin.txt"
  content = templatefile("${path.module}/templates/bulletin.tftpl", {
    station  = var.station
    sol      = var.sol
    readings = var.readings
  })
}
