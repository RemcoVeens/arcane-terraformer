# 🛡️ The Gatekeepers of Quest 2.4 — don't edit me.

run "first_shelter" {
  command = apply

  assert {
    condition     = fileexists(output.shelter_path)
    error_message = "The first shelter should exist on disk."
  }

  assert {
    condition     = startswith(basename(output.shelter_path), "shelter-")
    error_message = "The shelter's filename should start with \"shelter-\" and be unique per design. Got: ${basename(output.shelter_path)}"
  }
}

run "redesigned_shelter" {
  command = apply

  variables {
    design = "lava tube"
  }

  assert {
    condition     = output.shelter_path != run.first_shelter.shelter_path
    error_message = "A new design should get a new filename (still ${output.shelter_path})."
  }

  assert {
    condition     = fileexists(output.shelter_path)
    error_message = "After the redesign, the new shelter's file is GONE. With create_before_destroy and one shared filename, destroying the old shelter deletes the new one's file."
  }

  assert {
    condition     = !fileexists(run.first_shelter.shelter_path)
    error_message = "The old shelter should be destroyed after the new one stands."
  }

  assert {
    condition     = local_file.shelter.content == "Shelter of design: lava tube\n"
    error_message = "Unexpected shelter content: ${local_file.shelter.content}"
  }
}
