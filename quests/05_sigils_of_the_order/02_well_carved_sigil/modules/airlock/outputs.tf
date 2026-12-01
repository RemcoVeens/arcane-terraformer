# The public API of the airlock sigil.

# TODO 2: add an output `door_path` (with a description): the door file's filename.

# TODO 3: tested on its own, the Engine refuses this one. Why?
output "code" {
  description = "The door code."
  value       = random_password.code.result
}
