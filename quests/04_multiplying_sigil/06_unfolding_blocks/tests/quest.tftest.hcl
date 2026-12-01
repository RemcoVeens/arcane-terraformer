# 🛡️ The Gatekeepers of Quest 4.6 — don't edit me.

# No Docker needed: a mock provider knows the docker schema but never talks to a daemon.
mock_provider "docker" {}

run "every_airlock_opens" {
  command = plan

  assert {
    condition     = length(docker_container.dome.ports) == length(var.airlocks)
    error_message = "There are ${length(var.airlocks)} airlocks, but the dome has ${length(docker_container.dome.ports)} ports blocks. Unfold one per airlock with a dynamic block."
  }

  assert {
    condition     = sort([for p in docker_container.dome.ports : tostring(p.internal)]) == tolist(["8080", "8081", "8082"])
    error_message = "The internal ports should be the airlocks' ports (8080, 8081, 8082). Got: ${jsonencode(docker_container.dome.ports[*].internal)}"
  }

  assert {
    condition     = alltrue([for p in docker_container.dome.ports : p.external == p.internal + 10000])
    error_message = "Every external port should be the internal port + 10000. Got: ${jsonencode(docker_container.dome.ports)}"
  }
}

run "the_wards_are_woven" {
  command = plan

  assert {
    condition     = tomap({ for l in docker_container.dome.labels : l.label => l.value }) == var.wards
    error_message = "The labels should be exactly var.wards (district = tharsis, order = arcane). Got: ${jsonencode(docker_container.dome.labels)}"
  }
}

run "a_sealed_dome" {
  command = plan

  variables {
    airlocks = {}
    wards    = { sealed = "true" }
  }

  assert {
    condition     = length(docker_container.dome.ports) == 0
    error_message = "With no airlocks, there should be no ports blocks at all."
  }

  assert {
    condition     = length(docker_container.dome.labels) == 1
    error_message = "With one ward, there should be one labels block."
  }
}
