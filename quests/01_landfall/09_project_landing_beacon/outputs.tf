# TODO 6: three outputs
#   callsign      — the callsign
#   beacon        — the content of the beacon file
#   manifest_path — the filename of the manifest

output "callsign" {
  value = random_pet.callsign.id
}
output "beacon" {
  value = local_file.beacon.content
}

output "manifest_path" {
  value = local_file.manifest.filename
}
