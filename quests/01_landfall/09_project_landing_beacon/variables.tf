# TODO 5: declare the three variables, each with a description and a precise type.
#
#   colony   — an object with
#                name — string
#                site — an object with name (string), latitude (number), longitude (number)
#                       and elevation (optional number, default -2600)
#   crew     — a list of objects, each with name (string) and role (string)
#   supplies — a map of numbers, default {} (an empty map)

variable "colony" {
  description = "info about the colony"
  type = object({
    name = string
    site = object({
      name      = string
      latitude  = number
      longitude = number
      elevation = optional(number, -2600)
    })
  })
}
variable "crew" {
  type = list(
    object(
      { name = string
        role = string
      }
    )
  )
}
variable "supplies" {
  type    = map(number)
  default = {}
}
