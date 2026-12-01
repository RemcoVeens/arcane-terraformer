variable "settlements" {
  description = "The settlements to found, by key (lowercase, used in paths and names)."
  type = map(object({
    population = number
    domes      = optional(number, 2)
  }))
}
