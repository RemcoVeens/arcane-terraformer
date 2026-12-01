# ⚔️ Quest 1.6 — The Shapes of Things
# 📖 Read: book/src/01_landfall/06_shapes_of_things.md
#
# The outputs are done. The variables below accept *anything* (`type = any`),
# and that is exactly the problem. Give each variable a precise type.

variable "crew" {
  description = "Names of the crew. A name counts only once, however often it is written down."
  # TODO: a collection of strings in which duplicates disappear and order doesn't matter
  type = set(string)
}

variable "supplies" {
  description = "Crates of each supply, by supply name."
  # TODO: a map whose values are all numbers
  type = map(number)
}

variable "landing_site" {
  description = "Where we landed."
  # TODO: an object with
  #   name      — string (required)
  #   latitude  — number (required)
  #   longitude — number (required)
  #   elevation — number, OPTIONAL, defaulting to -2600
  type = object({
    name      = string
    latitude  = number
    longitude = number
    elevation = optional(number, -2600)
  })
}

output "crew_count" {
  value = length(var.crew)
}

output "water" {
  value = var.supplies["water"]
}

output "site" {
  value = "${var.landing_site.name} (${var.landing_site.latitude}, ${var.landing_site.longitude}) at ${var.landing_site.elevation} m"
}
