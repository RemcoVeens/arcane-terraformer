# 📚 The Order's archive: where to fetch sigils from, at work.
# These outputs are plain strings — the Gatekeepers check that you can WRITE
# a source address. (Nothing is downloaded; this course stays offline.)

# TODO 3a: output "registry_source" — the source address of the public registry
#   module "vpc", published by namespace "terraform-aws-modules", for provider "aws".
output "registry_source" {
  value = "TODO"
}

# TODO 3b: output "registry_version" — a version constraint that accepts 5.2.0
#   and every later 5.x release, but never 6.0.
output "registry_version" {
  value = "TODO"
}

# TODO 3c: output "git_source" — a source address for the module in the
#   SUBFOLDER modules/habitat of the git repository
#     https://github.com/arcane-order/sigils.git
#   pinned to the git tag v2.1.0. Use the explicit `git::` prefix.
output "git_source" {
  value = "TODO"
}
