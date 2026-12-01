# 🛡️ The Gatekeepers of Quest 2.1 — don't edit me.
#
# The runs share one state, like four applies in a row on the same planet.

run "founded_at_jezero" {
  command = apply

  assert {
    condition     = output.drill_depth == 40
    error_message = "The drill's output should echo its input, var.drill_depth (40). Got: ${jsonencode(output.drill_depth)}"
  }
}

run "a_new_motto" {
  command = apply

  variables {
    motto = "Dust to gardens"
  }

  assert {
    condition     = output.outpost_name == run.founded_at_jezero.outpost_name
    error_message = "Changing the motto must not rename the outpost (was ${run.founded_at_jezero.outpost_name}, now ${output.outpost_name})."
  }

  assert {
    condition     = output.drill_id == run.founded_at_jezero.drill_id
    error_message = "Changing the motto must not rebuild the drill."
  }
}

run "drilling_deeper" {
  command = apply

  variables {
    drill_depth = 80
  }

  assert {
    condition     = output.drill_depth == 80
    error_message = "The drill should now report depth 80. Got: ${jsonencode(output.drill_depth)}"
  }

  assert {
    condition     = output.drill_id == run.founded_at_jezero.drill_id
    error_message = "A new depth is an update in place: the drill should keep its id. Did you put the depth in triggers_replace instead of input?"
  }
}

run "moving_to_gale" {
  command = apply

  variables {
    site        = "Gale"
    drill_depth = 80
  }

  assert {
    condition     = output.outpost_name != run.founded_at_jezero.outpost_name
    error_message = "The outpost moved to a new site, so it needs a new name — but it is still ${output.outpost_name}. Did you give random_pet.outpost keepers that include var.site?"
  }

  assert {
    condition     = output.drill_id != run.drilling_deeper.drill_id
    error_message = "A new site must replace the drill (new id). Use triggers_replace with var.site."
  }
}
