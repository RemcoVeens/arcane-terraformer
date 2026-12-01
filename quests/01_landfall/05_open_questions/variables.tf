# TODO: declare three variables. Give each one a `description`.
#
#   colony_name — a string, NO default (the caller must always answer)
#   crew_size   — a number, default 4
#   motto       — a string, default "Per aspera ad Martem"

variable "colony_name" {
  description = "The name of the colony"
  type        = string
}

variable "crew_size" {
  description = "The size of the crew"
  type        = number
  default     = 4
}
variable "motto" {
  description = "The motto of the crew"
  type        = string
  default     = "Per aspera ad Martem"
}
