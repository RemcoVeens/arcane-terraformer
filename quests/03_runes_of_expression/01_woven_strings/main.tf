# ⚔️ Quest 3.1 — Woven Strings
# 📖 Read: book/src/03_runes_of_expression/01_woven_strings.md
#
# The weather-witch wants three texts from the instruments. One exists and is
# subtly wrong; two are still missing. The Gatekeepers compare *exactly* —
# every space and newline counts. Their messages show the text JSON-encoded,
# so you can see each "\n" and every stray space.

terraform {
  required_version = ">= 1.7"
}

variable "station" {
  type    = string
  default = "Jezero"
}

variable "gases" {
  type    = list(string)
  default = ["CO2", "N2", "Ar"]
}

variable "alarm" {
  type    = bool
  default = true
}

# TODO 1: `header` — use an indented heredoc (<<-EOT) so it lines up with the
# code, producing exactly these three lines (each ending in a newline; the
# last two lines start with two spaces):
#
# Atmosphere watch
#   station: Jezero
#   gases:   3
output "header" {
  value = "TODO"
}

# TODO 2: `status` — a one-line string with an %{if} directive:
#   "Status: ALARM" when var.alarm is true, "Status: calm" otherwise.
output "status" {
  value = "TODO"
}

# TODO 3: ❌ `manifest` should look like this (every line ends in a newline):
#
# Station: Jezero
# Gases:
#   - CO2
#   - N2
#   - Ar
# Status: ALARM
#
# and, with no gases and no alarm, like this:
#
# Station: Gale
# Gases: none
# Status: calm
#
# The directives below are right, but the result is not: run `terraform plan`
# and look at the indentation. Read the book's pitfall about <<- and ~ , then
# fix it. (Keep the directives; you may change the heredoc and the indentation.)
output "manifest" {
  value = <<-EOT
    Station: ${var.station}
    %{if length(var.gases) > 0~}
    Gases:
    %{for g in var.gases~}
      - ${g}
    %{endfor~}
    %{else~}
    Gases: none
    %{endif~}
    Status: %{if var.alarm}ALARM%{else}calm%{endif}
  EOT
}
