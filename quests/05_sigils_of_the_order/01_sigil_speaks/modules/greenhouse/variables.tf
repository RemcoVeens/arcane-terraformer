# The sigil's inputs. Inside the module they are read as var.<name>,
# exactly like the variables of a root module.
#
# TODO 1: declare four variables, each with a description:
#   name    — string, REQUIRED (no default): every greenhouse needs a name
#   crops   — list of strings, default ["potato"]
#   area_m2 — number, default 100
#   out_dir — string, REQUIRED: the folder to write into (a module must not
#             guess where its caller wants files)
