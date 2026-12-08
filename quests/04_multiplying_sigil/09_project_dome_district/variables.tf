# TODO 1: four variables, each with a description, a precise type and its wards.
#   district     — string. Ward: 3–30 characters, lowercase letters, digits and
#                  dashes, starting with a letter.
variable "district" {
  type = string
  validation {
    condition     = can(regex("^[a-z][a-z1-9-]{2,29}$", var.district))
    error_message = "A ward is 3 to 30 characters: lowercase letters, digits and dashes, starting with a letter."
  }
}
#   domes        — a map (dome name → dome spec). Each spec is an object:
#                    biome    — string
#                    capacity — number
#                    shielded — bool, OPTIONAL, default false
#                  Wards (one validation block each, each with its own message):
#                    • at least one dome
#                    • every biome is one of "alpine", "desert", "forest", "wetland"
#                    • every capacity is a whole number from 1 to 500
variable "domes" {
  description = "the domes of the colony by name."
  type = map(object({
    biome    = string
    capacity = number
    shielded = optional(bool, false)
  }))
  validation {
    condition     = length(var.domes) > 0
    error_message = "There must be at least one dome."
  }

  validation {
    condition = alltrue([
      for d in values(var.domes) : contains(["alpine", "desert", "forest", "wetland"], d.biome)
    ])
    error_message = "Every biome must be one of: alpine, desert, forest, wetland."
  }

  validation {
    condition = alltrue([
      for d in values(var.domes) : d.capacity == floor(d.capacity) && d.capacity >= 1 && d.capacity <= 500
    ])
    error_message = "Every capacity must be a whole number from 1 to 500."
  }
}
#   population   — number. Ward: a whole number, 0 or more.
variable "population" {
  type        = number
  description = "how many live here"
  validation {
    condition     = var.population > 0
    error_message = "needs more then 0"
  }
  validation {
    condition     = floor(var.population) == var.population
    error_message = "whole numbers only"
  }
}
#   storm_season — bool, default false. Passing null must still mean false.
variable "storm_season" {
  type     = bool
  default  = false
  nullable = false
}
