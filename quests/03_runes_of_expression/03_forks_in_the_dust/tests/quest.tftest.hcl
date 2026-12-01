# 🛡️ The Gatekeepers of Quest 3.3 — don't edit me.

run "a_calm_sol" {
  command = plan

  variables {
    storm_level = 1
  }

  assert {
    condition     = local_file.orders.content == "Storm level 1: carry on.\nSigned, the Order.\n"
    error_message = "In calm weather, without an operator, the orders should be \"Storm level 1: carry on.\\nSigned, the Order.\\n\". Got: ${jsonencode(local_file.orders.content)}"
  }

  assert {
    condition     = local_file.orders.file_permission == "0777"
    error_message = "Unrestricted orders should leave file_permission unset (null), so the provider's default \"0777\" applies. Got: \"${local_file.orders.file_permission}\""
  }

  assert {
    condition     = length(output.actions) == 0
    error_message = "In calm weather, actions should be an empty list. Got: ${jsonencode(output.actions)}"
  }
}

run "the_storm_rises" {
  command = plan

  variables {
    storm_level = 4
    restricted  = true
    operator    = "Sana"
  }

  assert {
    condition     = local_file.orders.content == "Storm level 4: seal the domes.\nSigned, Sana.\n"
    error_message = "In a level-4 storm, signed by Sana, the orders should be \"Storm level 4: seal the domes.\\nSigned, Sana.\\n\". Got: ${jsonencode(local_file.orders.content)}"
  }

  assert {
    condition     = local_file.orders.file_permission == "0600"
    error_message = "Restricted orders should have file_permission \"0600\". Got: \"${local_file.orders.file_permission}\""
  }

  assert {
    condition     = length(output.actions) == 2
    error_message = "In a storm, actions should list the two actions."
  }
}

run "the_threshold_is_three" {
  command = plan

  variables {
    storm_level = 3
  }

  assert {
    condition     = local.orders == "seal the domes"
    error_message = "At storm_level 3 the domes must already be sealed (3 or more). Got: \"${local.orders}\""
  }
}
