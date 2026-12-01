variable "prefix" {
  description = "Prefix for every Docker object's name. Names are unique per Docker host."
  type        = string
  default     = "tfmars-colony"
}

variable "colony_name" {
  description = "The colony's name, shown on the status page."
  type        = string
}

variable "crew" {
  description = "Names of the crew, shown on the status page."
  type        = list(string)
}

variable "web_port" {
  description = "Host port for the status page (bound to 127.0.0.1)."
  type        = number
  default     = 18088
}
