# ⚔️ Quest 2.2 — Threads of Fate
# 📖 Read: book/src/02_memory_of_the_planet/02_threads_of_fate.md
#
# This ritual is broken. Run `terraform plan` and read the error.
#
# The Engine builds a graph from your references and walks it, doing as much
# as it can in parallel. Two data sources below read files that the ritual
# itself creates — but the Engine can't see that, so it reads them while
# scrying (planning), before anything exists.
#
# Fix BOTH, without renaming anything, so the ritual works from an empty planet.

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

resource "random_integer" "population" {
  min = 40
  max = 60
}

resource "local_file" "census" {
  filename = "${path.module}/out/census.txt"
  content  = "population=${random_integer.population.result}\n"
}

# TODO 1: there IS a value to follow here. Don't type the path a second time:
# reference the census resource, and the Engine will see the thread by itself.
data "local_file" "census_readback" {
  filename   = "${path.module}/out/census.txt"
  depends_on = [local_file.census]
}

# The ignition writes its log as a *side effect* (a provisioner runs a shell
# command). No attribute of this resource describes that file.
resource "terraform_data" "ignition" {
  input = "${path.module}/out/ignition.log"

  provisioner "local-exec" {
    command = "mkdir -p '${path.module}/out' && echo 'engines lit' > '${self.input}'"
  }

  provisioner "local-exec" {
    when    = destroy
    command = "rm -f '${self.input}'"
  }
}

# TODO 2: here the dependency is hidden in a side effect. Tell the Engine
# explicitly that this must wait for terraform_data.ignition.
data "local_file" "ignition_log" {
  filename   = "${path.module}/out/ignition.log"
  depends_on = [terraform_data.ignition]
}

resource "local_file" "report" {
  filename = "${path.module}/out/report.txt"
  content  = "Census: ${trimspace(data.local_file.census_readback.content)}. Ignition: ${trimspace(data.local_file.ignition_log.content)}.\n"
}
