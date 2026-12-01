# TODO 5: three outputs
#   registry        — a map from habitat key to its random name, e.g. { alpha = "brave-otter", … }
#                     Hint: { for key, pet in random_pet.name : key => pet.id }
#   habitat_count   — how many habitat files the registry manages (length of …)
#   key_fingerprint — the first 8 characters of the sha256 of the registry key.
#                     The key is sensitive, and so is anything derived from it:
#                     nonsensitive(substr(sha256(random_password.registry_key.result), 0, 8))


output "registry" {
  value = { for key, pet in random_pet.name : key => pet.id }
}

output "habitat_count" {
  value = length(local_file.habitat)
}
output "key_fingerprint" {
  value = nonsensitive(substr(sha256(random_password.registry_key.result), 0, 8))
}
