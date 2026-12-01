# The inputs are given. Read them: the shapes matter for your expressions.

variable "colony" {
  description = "Name of the colony the report is for."
  type        = string
  default     = "Ares Prime"
}

variable "sol" {
  description = "The Martian day of the report."
  type        = number
}

variable "readings" {
  description = "Raw instrument readings, in the order they arrived."
  type = list(object({
    station = string
    gas     = string
    value   = number
  }))
}

variable "thresholds" {
  description = "Alert when a reading of this gas is ABOVE this value. Gases not listed never alert."
  type        = map(number)
  default     = {}
}
