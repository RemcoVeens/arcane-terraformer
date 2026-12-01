# 🛡️ The Gatekeepers of Quest 4.5 — don't edit me.

run "every_keeper_commissioned" {
  command = apply

  assert {
    condition     = keys(local_file.commission) == keys(random_pet.keeper)
    error_message = "There should be exactly one commission per keeper (${jsonencode(keys(random_pet.keeper))}). Got: ${jsonencode(keys(local_file.commission))}"
  }

  assert {
    condition     = local_file.commission["utopia"].content == "${random_pet.keeper["utopia"].id} keeps utopia (wetland).\n"
    error_message = "utopia's commission should say \"${random_pet.keeper["utopia"].id} keeps utopia (wetland).\\n\". Got: ${local_file.commission["utopia"].content}"
  }

  assert {
    condition     = endswith(local_file.commission["olympus"].filename, "out/commission-olympus.txt")
    error_message = "olympus's commission should be written to out/commission-olympus.txt."
  }

  assert {
    condition     = output.keepers == { olympus = random_pet.keeper["olympus"].id, utopia = random_pet.keeper["utopia"].id }
    error_message = "keepers should map each staffed dome to its keeper's name. Got: ${jsonencode(output.keepers)}"
  }
}

run "tharsis_gets_staff" {
  command = apply

  variables {
    domes = {
      olympus = { biome = "alpine", staffed = true }
      tharsis = { biome = "desert", staffed = true }
      utopia  = { biome = "wetland", staffed = true }
    }
  }

  assert {
    condition     = keys(local_file.commission) == ["olympus", "tharsis", "utopia"]
    error_message = "When tharsis is staffed, it gets a keeper — and its keeper a commission."
  }

  assert {
    condition     = local_file.commission["tharsis"].content == "${random_pet.keeper["tharsis"].id} keeps tharsis (desert).\n"
    error_message = "tharsis's commission should name its new keeper and its biome."
  }
}
