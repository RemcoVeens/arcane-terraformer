# 🧪 A helper module, only for the Gatekeepers: it writes a survey file.
#
# TODO 1: a terraform block requiring hashicorp/local ~> 2.5.
#
# TODO 2: a variable "sites" — a list of objects with name (string),
#         water (number) and radiation (number).
#
# TODO 3: a local_file "survey" writing ${path.module}/out/survey.json with
#         the content jsonencode({ sites = var.sites }).
#
# TODO 4: an output "path" — the survey file's filename.
