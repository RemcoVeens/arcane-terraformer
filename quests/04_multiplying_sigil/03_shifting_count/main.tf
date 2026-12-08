# ⚔️ Quest 4.3 — The Shifting Count
# 📖 Read: book/src/04_multiplying_sigil/03_shifting_count.md
#
# This ritual WORKS, and it already stands on Mars: three domes, raised with
# `count`. Then the council decides to abandon tharsis, the dome in the middle.
# The Oracle (check.sh) casts this ritual in a lab, removes tharsis from the
# list, and scries. Run `just quest` and read what it sees.
#
# Your job is a REFACTOR — the domes that already stand must not be touched:
#   TODO 1: raise the domes with for_each over the dome names instead of count.
#           Keep the filename and content exactly the same.
#   TODO 2: the domes already stand at addresses local_file.dome[0], [1] and [2].
#           Tell the Engine where each one moved to with three `moved` blocks,
#           or it will unmake all three domes and raise them again.
# Keep the variable as it is: callers still pass a list.

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "domes" {
  description = "Names of the domes to raise."
  type        = list(string)
  default     = ["olympus", "tharsis", "utopia"]
}

resource "local_file" "dome" {
  for_each = toset(var.domes)

  filename = "${path.module}/out/${each.value}.txt"
  content  = "Dome ${each.value} stands.\n"
}

output "dome_files" {
  value = [for d in local_file.dome : d.filename]
}

moved {
  from = local_file.dome[0]
  to   = local_file.dome["olympus"]
}
moved {
  from = local_file.dome[1]
  to   = local_file.dome["tharsis"]
}
moved {
  from = local_file.dome[2]
  to   = local_file.dome["utopia"]
}
