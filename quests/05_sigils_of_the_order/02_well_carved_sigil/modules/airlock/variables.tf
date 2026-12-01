variable "name" {
  description = "Name of the airlock."
  type        = string
}

variable "out_dir" {
  description = "Folder to write the airlock file into."
  type        = string
}

# TODO 1: almost every airlock cycles in 30 seconds.
variable "cycle_seconds" {
  description = "How long one airlock cycle takes, in seconds."
  type        = number
}
