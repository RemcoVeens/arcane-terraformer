# 🔮 The Outpost Sigil — carved in the old style. Fix its providers.

# TODO 1: this block CONFIGURES a provider inside a child module (and carries
# its version constraint in the old, deprecated place). Remove it.
provider "random" {
  version = "~> 3.6"
}

# TODO 2: a terraform block with required_version and required_providers
# (local ~> 2.5, random ~> 3.6).


variable "moon" {
  description = "Which moon the outpost watches."
  type        = string
}

variable "out_dir" {
  description = "Folder to write the outpost file into."
  type        = string
}

resource "random_pet" "callsign" {
  prefix = var.moon
  length = 1
}

resource "local_file" "outpost" {
  filename = "${var.out_dir}/outpost-${var.moon}.txt"
  content  = "🛰️ Outpost ${random_pet.callsign.id} watches ${var.moon}.\n"
}

output "callsign" {
  description = "The outpost's callsign."
  value       = random_pet.callsign.id
}
