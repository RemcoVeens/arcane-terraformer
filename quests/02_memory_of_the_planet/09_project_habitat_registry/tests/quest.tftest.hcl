# 🛡️ The Gatekeepers of Project 2.9 — don't edit me.
# (The refactor itself — zero destroys — is judged by the Oracle, check.sh.)

run "the_registry_v2" {
  command = apply

  assert {
    condition     = sort(keys(local_file.habitat)) == tolist(["alpha", "beta", "delta"])
    error_message = "There should be one local_file.habitat per key of var.habitats (alpha, beta, delta). Got: ${jsonencode(keys(local_file.habitat))}"
  }

  assert {
    condition     = endswith(local_file.habitat["alpha"].filename, "out/habitats/alpha.json")
    error_message = "Each habitat's file must stay where it is today: out/habitats/<key>.json. Got: ${local_file.habitat["alpha"].filename}"
  }

  assert {
    condition     = jsondecode(local_file.habitat["delta"].content) == { name = random_pet.name["delta"].id, biome = "hydroponics", capacity = 6 }
    error_message = "delta.json should hold its name, biome and capacity, exactly like the legacy files. Got: ${local_file.habitat["delta"].content}"
  }

  assert {
    condition     = local_file.habitat["beta"].content == jsonencode({ name = random_pet.name["beta"].id, biome = "workshop", capacity = 8 })
    error_message = "beta.json must be byte-for-byte the same shape as today's file, or the Engine would replace it. Got: ${local_file.habitat["beta"].content}"
  }

  assert {
    condition     = length(random_password.registry_key.result) == 24
    error_message = "The registry key should still be 24 characters long."
  }

  assert {
    condition     = output.registry == { alpha = random_pet.name["alpha"].id, beta = random_pet.name["beta"].id, delta = random_pet.name["delta"].id }
    error_message = "Output registry should map each habitat key to its name. Got: ${jsonencode(output.registry)}"
  }

  assert {
    condition     = output.habitat_count == 3
    error_message = "Output habitat_count should be 3. Got: ${jsonencode(output.habitat_count)}"
  }
}

run "habitats_come_and_go" {
  command = apply

  variables {
    habitats = {
      alpha = { biome = "greenhouse", capacity = 12 }
      omega = { biome = "observatory", capacity = 2 }
    }
  }

  assert {
    condition     = output.registry["alpha"] == run.the_registry_v2.registry["alpha"]
    error_message = "Adding and removing other habitats must not rename alpha."
  }

  assert {
    condition     = output.habitat_count == 2
    error_message = "With two habitats, the registry should manage two files."
  }

  assert {
    condition     = output.key_fingerprint == run.the_registry_v2.key_fingerprint
    error_message = "Changing the habitats must not rotate the registry key."
  }
}

run "rotating_the_key" {
  command = apply

  variables {
    key_epoch = 2
  }

  assert {
    condition     = output.key_fingerprint != run.the_registry_v2.key_fingerprint
    error_message = "Bumping key_epoch should rotate (replace) the registry key, but its fingerprint is unchanged. Use lifecycle { replace_triggered_by = [terraform_data.key_epoch] }."
  }

  assert {
    condition     = output.registry["alpha"] == run.the_registry_v2.registry["alpha"]
    error_message = "Rotating the key must not rename any habitat."
  }
}
