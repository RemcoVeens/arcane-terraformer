variable "world" {
  description = "Which world this is."
  type        = string
  default     = "dev"
}

variable "domes" {
  description = "How many domes to raise."
  type        = number
  default     = 1
}

variable "shift" {
  description = "Which shift is on duty."
  type        = string
  default     = "night"
}

variable "commander" {
  description = "Who commands the colony. No scroll knows — someone has to say it."
  type        = string
}
