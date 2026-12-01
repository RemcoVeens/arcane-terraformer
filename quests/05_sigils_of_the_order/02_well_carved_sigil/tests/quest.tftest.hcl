# 🛡️ The Gatekeepers of Quest 5.2 — don't edit me.

run "the_airlocks_cycle" {
  command = apply

  assert {
    condition     = output.door_paths == ["./out/airlock-north.txt", "./out/airlock-south.txt"]
    error_message = "door_paths should list the two door files, read from each module's door_path output. Got: ${jsonencode(output.door_paths)}"
  }

  assert {
    condition     = module.north.door_path == output.door_paths[0]
    error_message = "The sigil should have an output `door_path`: the door file's filename."
  }

  assert {
    condition     = length(output.north_code) == 8
    error_message = "north_code should be the north airlock's 8-character door code."
  }
}

# Below, the sigil is tested on its own (more in Chapter 7).
run "thirty_seconds_unless_told_otherwise" {
  command = apply

  module {
    source = "./modules/airlock"
  }

  variables {
    name    = "probe"
    out_dir = "./out"
  }

  assert {
    condition     = output.door_path == "./out/airlock-probe.txt"
    error_message = "door_path should be the door file's filename. Got: ${output.door_path}"
  }

  assert {
    condition     = file(output.door_path) == "🚪 Airlock probe: cycles in 30 s.\n"
    error_message = "Without cycle_seconds, an airlock should cycle in 30 s (a default, not a required input)."
  }
}

run "the_cargo_lock_is_slow" {
  command = apply

  module {
    source = "./modules/airlock"
  }

  variables {
    name          = "cargo"
    out_dir       = "./out"
    cycle_seconds = 90
  }

  assert {
    condition     = file(output.door_path) == "🚪 Airlock cargo: cycles in 90 s.\n"
    error_message = "A caller that passes cycle_seconds = 90 should get a 90 s airlock."
  }
}
