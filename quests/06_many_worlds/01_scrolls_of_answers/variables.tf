variable "colony_name" {
  description = "Name of the colony."
  type        = string
}

variable "crew" {
  description = "Names of the crew."
  type        = list(string)
}

variable "landing_site" {
  description = "Where we land."
  type = object({
    name      = string
    latitude  = number
    longitude = number
  })
}

variable "domes" {
  description = "How many domes to raise."
  type        = number
}
