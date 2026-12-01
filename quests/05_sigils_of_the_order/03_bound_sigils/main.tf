# ⚔️ Quest 5.3 — Bound Sigils
# 📖 Read: book/src/05_sigils_of_the_order/03_bound_sigils.md
#
# Three sigils, each doing ONE thing well (all complete — read them):
#   modules/survey  — picks a landing site.   No inputs. Output: site (an object)
#   modules/habitat — builds on a site.       Inputs: name, site, out_dir. Output: address
#   modules/relay   — broadcasts messages.    Inputs: messages, out_dir. Output: path
#
# Bind them together: one sigil's OUTPUT becomes another sigil's INPUT.
# The Engine follows those references to decide what to build first.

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

# TODO 1: module "survey" — source "./modules/survey" (it needs no inputs)


# TODO 2: module "habitat" — source "./modules/habitat", with
#   name    = "Ares"
#   site    = the survey's `site` output
#   out_dir = "${path.module}/out"


# TODO 3: module "relay" — source "./modules/relay", with
#   messages = a list with ONE element: the habitat's `address` output
#   out_dir  = "${path.module}/out"


# TODO 4: output "address"    — the habitat's address
#         output "relay_path" — the relay's path
