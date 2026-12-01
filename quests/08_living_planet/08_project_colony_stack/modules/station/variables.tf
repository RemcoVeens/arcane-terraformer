# The station's contract — done. Read it: main.tf must honour every input.

variable "name" {
  description = "Container name; also its DNS name on the network."
  type        = string
}

variable "image_id" {
  description = "ID of an image that is already pulled."
  type        = string
}

variable "network" {
  description = "Name of the Docker network to join."
  type        = string
}

variable "command" {
  description = "Command to run instead of the image's default. null = the image's default."
  type        = list(string)
  default     = null
}

variable "port" {
  description = "Publish this container port on this host port (on 127.0.0.1). null = publish nothing."
  type = object({
    internal = number
    external = number
  })
  default = null
}

variable "files" {
  description = "Files to upload into the container before it starts: path in the container → content."
  type        = map(string)
  default     = {}
}

variable "volume" {
  description = "A named volume to mount. null = no volume."
  type = object({
    name   = string
    target = string
  })
  default = null
}
