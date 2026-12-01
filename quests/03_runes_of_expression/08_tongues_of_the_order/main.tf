# ⚔️ Quest 3.8 — Tongues of the Order
# 📖 Read: book/src/03_runes_of_expression/08_tongues_of_the_order.md
#
# The calibration crew speaks JSON (data/calibration.json). The station's
# control system wants JSON too, and the old weather dome only reads YAML.
# Translate — and never build JSON or YAML by gluing strings together.

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "motto" {
  type    = string
  default = "Breathe \"slowly\", mage"
}

locals {
  # TODO 1: read data/calibration.json (relative to this module) and decode it
  calibration = null

  # TODO 2: the document for the station, an object with
  #   station     = the "station" from the calibration file
  #   motto       = var.motto
  #   gases       = the NAMES of the gases in the calibration file  → ["co2", "o2"]
  #   maintainers = the maintainers from the calibration file
  station_doc = null
}

# TODO 3: the co2 offset from the calibration file (-1.5)
output "co2_offset" {
  value = null
}

# TODO 4: ❌ hand-glued JSON. Look at the default motto — then let jsonencode
#   write the whole station_doc instead.
resource "local_file" "station_json" {
  filename = "${path.module}/out/station.json"
  content  = "{\"station\": \"Jezero\", \"motto\": \"${var.motto}\"}"
}

# TODO 5: local_file "station_yaml" → out/station.yaml, the YAML encoding of station_doc
