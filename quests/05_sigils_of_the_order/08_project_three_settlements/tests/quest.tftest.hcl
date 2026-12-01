# 🛡️ The Gatekeepers of Project 5.8 — don't edit me.

variables {
  settlements = {
    olympus = { population = 120, domes = 3 }
    jezero  = { population = 45 }
    gale    = { population = 80, domes = 1 }
  }
}

run "three_settlements_stand" {
  command = apply

  assert {
    condition     = keys(module.settlement) == ["gale", "jezero", "olympus"]
    error_message = "There should be one module instance per settlement, keyed by its key (for_each). Keys: ${jsonencode(keys(module.settlement))}"
  }

  assert {
    condition     = keys(output.census) == ["gale", "jezero", "olympus"]
    error_message = "Output census should map every settlement key to its census."
  }

  assert {
    condition     = output.total_population == 245
    error_message = "120 + 45 + 80 = 245 souls. Got: ${output.total_population}"
  }

  assert {
    condition     = output.census.olympus.habitats == ["./out/olympus/habitat-1.txt", "./out/olympus/habitat-2.txt", "./out/olympus/habitat-3.txt"]
    error_message = "Olympus (3 domes) should have out/olympus/habitat-1.txt … habitat-3.txt. Got: ${jsonencode(output.census.olympus.habitats)}"
  }

  assert {
    condition     = output.census.jezero.domes == 2 && length(output.census.jezero.habitats) == 2
    error_message = "Jezero gave no domes, so it should get the default of 2 (and two habitat files)."
  }

  assert {
    condition     = startswith(output.census.gale.name, "gale-") && length(split("-", output.census.gale.name)) == 3
    error_message = "A settlement's name should be its key plus two random words, like \"gale-brave-otter\". Got: ${output.census.gale.name}"
  }

  assert {
    condition     = module.settlement["gale"].name == output.census.gale.name
    error_message = "The sigil's `name` output and the census's `name` should be the same settlement name."
  }

  assert {
    condition     = file(output.census.gale.habitats[0]) == "🏠 Habitat 1 of ${output.census.gale.name}\n"
    error_message = "Gale's first habitat file should say \"🏠 Habitat 1 of <name>\" and a newline. Got: ${file(output.census.gale.habitats[0])}"
  }

  assert {
    condition     = output.census.gale.census_path == "./out/gale/census.json"
    error_message = "The census file should be <out_dir>/<key>/census.json. Got: ${output.census.gale.census_path}"
  }

  assert {
    condition     = jsondecode(file(output.census.gale.census_path)) == { settlement = "gale", name = output.census.gale.name, population = 80, domes = 1 }
    error_message = "census.json should hold exactly settlement, name, population and domes. Got: ${file(output.census.gale.census_path)}"
  }
}

# The sigil on its own, as the Order's other colonies would call it (Chapter 7).
run "the_sigil_stands_alone" {
  command = apply

  module {
    source = "./modules/settlement"
  }

  variables {
    key        = "probe"
    population = 7
    out_dir    = "./out"
  }

  assert {
    condition     = output.census.population == 7 && output.census.domes == 2 && length(output.census.habitats) == 2
    error_message = "Called with only key, population and out_dir, the sigil should build the default 2 domes."
  }
}
