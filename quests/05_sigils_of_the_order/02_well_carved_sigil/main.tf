# ⚔️ Quest 5.2 — A Well-Carved Sigil
# 📖 Read: book/src/05_sigils_of_the_order/02_well_carved_sigil.md
#
# ❌ An apprentice carved the airlock sigil (modules/airlock/) and the Engine
# refuses it. The root below is how the Order WANTS to use it — keep this file
# as it is, except for the TODO. Fix the sigil, one error at a time:
#
#   TODO 1 (modules/airlock/variables.tf): nearly every airlock cycles in 30
#           seconds. Callers shouldn't have to say so: give cycle_seconds a default.
#   TODO 2 (modules/airlock/outputs.tf + below): the root reaches INSIDE the sigil
#           for a resource. Not allowed: a module's outputs are its only public API.
#           Add an output `door_path` to the sigil and use it below.
#   TODO 3 (modules/airlock/outputs.tf): the Gatekeepers also test the sigil ON
#           ITS OWN, and then the Engine refuses to echo the door code. Read its
#           error and do what it asks: a good sigil marks its own secrets.

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

module "north" {
  source  = "./modules/airlock"
  name    = "north"
  out_dir = "${path.module}/out"
}

module "south" {
  source        = "./modules/airlock"
  name          = "south"
  out_dir       = "${path.module}/out"
  cycle_seconds = 90 # the big cargo lock is slow
}

output "door_paths" {
  # TODO 2: don't reach into the module — use its `door_path` output instead.
  value = [module.north.local_file.door.filename, module.south.local_file.door.filename]
}

output "north_code" {
  value     = module.north.code
  sensitive = true
}
