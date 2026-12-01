# ⚔️ Quest 1.3 — Matter from Thought
# 📖 Read: book/src/01_landfall/03_matter_from_thought.md
#
# Time to make something real: the colony's first log, as a file on disk.

terraform {
  required_version = ">= 1.7"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

# TODO 1: declare a `local_file` resource named `landing_log` with
#   - filename        = "${path.module}/out/landing.log"
#   - content         = "Day 1: the Order has landed on Mars.\n"
#   - file_permission = "0640"
resource "local_file" "landing_log" {
  filename        = "${path.module}/out/landing.log"
  content         = "Day 1: the Order has landed on Mars.\n"
  file_permission = "0640"
}


# TODO 2: declare a second `local_file` named `notice` with
#   - filename = "${path.module}/out/notice.txt"
#   - content  = "Log kept at <the filename of landing_log>"
#     Don't type the path again: *reference* the other resource's attribute
#     inside the string with ${ ... }.
resource "local_file" "notice" {
  filename = "${path.module}/out/notice.txt"
  content  = "Log kept at ${local_file.landing_log.filename}"
}
