# ⚔️ Quest 3.0 — The Mage's Shorthand
# 📖 Read: book/src/03_runes_of_expression/00_shorthand.md
#
# Three instrument logs, three copies of the same incantation for their names
# and headers. Copies drift apart: one of them already did, and the Gatekeepers
# noticed. Don't just fix the typo — make drift impossible.
#
# TODO 1: add a `locals` block with
#   slug    = the colony name, lowercased, spaces replaced by "-"   → "ares-prime"
#   prefix  = "<slug>-sol-<sol>"                                     → "ares-prime-sol-42"
#             (build it from local.slug — locals may use other locals)
#   banner  = "[<COLONY IN CAPITALS> · SOL <sol>]"                   → "[ARES PRIME · SOL 42]"
#   log_dir = "<this module's folder>/out"
#
# TODO 2: rewrite the three resources to use local.log_dir, local.prefix and
#         local.banner. When you're done, `replace(` and `upper(` should each
#         appear exactly ONCE in this file (the Oracle counts them).

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "colony" {
  type    = string
  default = "Ares Prime"
}

variable "sol" {
  type    = number
  default = 42
}

resource "local_file" "pressure_log" {
  filename = "${path.module}/out/${lower(replace(var.colony, " ", "-"))}-sol-${var.sol}-pressure.log"
  content  = "[${upper(var.colony)} · SOL ${var.sol}] pressure log opened\n"
}

resource "local_file" "dust_log" {
  filename = "${path.module}/out/${lower(replace(var.colony, " ", "-"))}-sol-${var.sol}-dust.log"
  content  = "[${upper(var.colony)} · SOL ${var.sol}] dust log opened\n"
}

resource "local_file" "gas_log" {
  filename = "${path.module}/out/${lower(replace(var.colony, " ", "_"))}-sol-${var.sol}-gas.log"
  content  = "[${upper(var.colony)} · SOL ${var.sol}] gas log opened\n"
}
