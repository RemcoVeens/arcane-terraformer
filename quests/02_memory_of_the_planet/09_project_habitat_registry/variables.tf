variable "habitats" {
  description = "Every habitat in the registry, by key."
  type = map(object({
    biome    = string
    capacity = number
  }))
  default = {
    alpha = { biome = "greenhouse", capacity = 12 }
    beta  = { biome = "workshop", capacity = 8 }
    delta = { biome = "hydroponics", capacity = 6 }
  }
}

variable "key_epoch" {
  description = "Bump this number to rotate the registry key."
  type        = number
  default     = 1
}
