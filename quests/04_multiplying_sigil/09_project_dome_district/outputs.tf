# TODO 9: four outputs
#   total_capacity   — the district's total capacity
#   keepers          — a map: dome name → keeper name
#   district_map     — the filename of the district map
#   shield_generator — the shield generator's filename, or null

output "total_capacity" {
  value = local.total_capacity
}
output "keepers" {
  value = { for name, keeper in random_pet.keeper : name => keeper.id }
}
output "district_map" {
  value = local_file.district_map.filename
}
output "shield_generator" {
  value = one(local_file.shield_generator[*].filename)
}
