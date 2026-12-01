# 🛡️ The Gatekeepers of Project 6.7 — don't edit me.
#
# Every run only scries (command = plan), so the Gatekeepers never touch the
# worlds you cast for real. They READ the orbital stack's real memory: cast
# orbital/ first. And they can't select workspaces — the Oracle (check.sh)
# visits those.
#
# Tests can't load a -var-file, so the dev and prod answers are repeated here.
# Keep dev.tfvars and prod.tfvars in sync with them.

run "the_dev_world" {
  command = plan

  variables {
    environment         = "dev"
    domes               = 1
    oxygen_reserve_days = 7
  }

  assert {
    condition     = length(local_file.dome) == 1 && endswith(local_file.dome[0].filename, "out/dev/dome-1.txt")
    error_message = "dev should have exactly one dome, at out/dev/dome-1.txt."
  }

  assert {
    condition     = local_file.dome[0].content == "Dome 1 of Ares Prime (dev)\n"
    error_message = "Unexpected dome content: \"${local_file.dome[0].content}\" (colony_name should default to \"Ares Prime\")."
  }

  assert {
    condition     = endswith(local_file.manifest.filename, "out/dev/manifest.json") && local_file.manifest.file_permission == "0644"
    error_message = "dev's manifest should be out/dev/manifest.json, writable (0644)."
  }

  assert {
    condition     = jsondecode(local_file.manifest.content).docking_port == "D-7" && output.docking_port == "D-7"
    error_message = "dev docks at the orbital stack's docking_ports[\"dev\"] (D-7), in the manifest and in the output."
  }

  assert {
    condition     = startswith(jsondecode(local_file.manifest.content).station, "station-") && jsondecode(local_file.manifest.content).frequency_mhz == 1420
    error_message = "The manifest's station and frequency_mhz should come from the orbital stack's state."
  }

  assert {
    condition     = length(local_file.vault) == 0
    error_message = "An unprotected world has no vault."
  }

  assert {
    condition     = output.environment == "dev" && endswith(output.manifest_path, "out/dev/manifest.json")
    error_message = "Outputs environment and manifest_path should describe the dev world."
  }
}

run "the_prod_world" {
  command = plan

  variables {
    environment         = "prod"
    domes               = 3
    oxygen_reserve_days = 90
    protected           = true
  }

  assert {
    condition     = length(output.dome_files) == 3 && endswith(output.dome_files[2], "out/prod/dome-3.txt")
    error_message = "prod should have three domes: out/prod/dome-1.txt … dome-3.txt (output dome_files)."
  }

  assert {
    condition     = local_file.manifest.file_permission == "0444"
    error_message = "A protected world's manifest is read-only: file_permission \"0444\"."
  }

  assert {
    condition     = length(local_file.vault) == 1 && endswith(local_file.vault[0].filename, "out/prod/vault.json")
    error_message = "A protected world keeps a sealed backup at out/prod/vault.json."
  }

  assert {
    condition     = length(local_file.vault) == 1 && local_file.vault[0].content == local_file.manifest.content
    error_message = "The vault should hold exactly the manifest's content."
  }

  assert {
    condition = jsondecode(local_file.manifest.content) == {
      environment         = "prod"
      colony              = "Ares Prime"
      domes               = 3
      oxygen_reserve_days = 90
      protected           = true
      station             = jsondecode(local_file.manifest.content).station
      frequency_mhz       = 1420
      docking_port        = "P-1"
    }
    error_message = "Unexpected prod manifest: ${local_file.manifest.content}"
  }
}

run "no_third_world" {
  command = plan

  variables {
    environment         = "staging"
    domes               = 1
    oxygen_reserve_days = 7
  }

  expect_failures = [var.environment]
}

run "a_colony_needs_a_dome" {
  command = plan

  variables {
    environment         = "dev"
    domes               = 0
    oxygen_reserve_days = 7
  }

  expect_failures = [var.domes]
}

run "prod_without_air_is_refused" {
  command = plan

  variables {
    environment         = "prod"
    domes               = 3
    oxygen_reserve_days = 7
    protected           = true
  }

  expect_failures = [local_file.manifest]
}
