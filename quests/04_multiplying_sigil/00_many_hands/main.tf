# ⚔️ Quest 4.0 — Many Hands
# 📖 Read: book/src/04_multiplying_sigil/00_many_hands.md
#
# One habitat is a camp. Three are a settlement. Don't copy-paste the
# resource three times: let ONE resource block raise as many as you ask for.

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "habitat_count" {
  description = "How many habitats to raise."
  type        = number
  default     = 3
}

# TODO 1: declare ONE `local_file` resource named `habitat` that is raised
#   var.habitat_count times (the `count` meta-argument). Each copy gets:
#     filename = "${path.module}/out/habitat-<its index>.txt"
#     content  = "Habitat <its index + 1> of <habitat_count>\n"
#   The first habitat has index 0, so its file is habitat-0.txt and its
#   content says "Habitat 1 of 3".

resource "local_file" "habitat" {
  count    = var.habitat_count
  filename = "${path.module}/out/habitat-${count.index}.txt"
  content  = "Habitat ${count.index + 1} of ${var.habitat_count}\n"
}

# TODO 2: output `first_habitat` — the filename of the FIRST habitat.
output "first_habitat" {
  value = local_file.habitat[0].filename
}


# TODO 3: output `all_habitats` — a list of the filenames of ALL habitats, in order.
#   (One short expression does it: the splat.)
output "all_habitats" {
  value = local_file.habitat[*].filename
}
