# 🛡️ The Gatekeepers of Quest 4.0 — don't edit me.

run "three_habitats" {
  command = apply

  assert {
    condition     = length(local_file.habitat) == 3
    error_message = "With habitat_count = 3 there should be 3 habitats, found ${length(local_file.habitat)}."
  }

  assert {
    condition     = endswith(local_file.habitat[0].filename, "out/habitat-0.txt")
    error_message = "The first habitat (index 0) should be written to out/habitat-0.txt. Got: ${local_file.habitat[0].filename}"
  }

  assert {
    condition     = local_file.habitat[1].content == "Habitat 2 of 3\n"
    error_message = "habitat[1] should say \"Habitat 2 of 3\\n\" (count.index starts at 0, the humans count from 1). Got: ${local_file.habitat[1].content}"
  }

  assert {
    condition     = output.first_habitat == local_file.habitat[0].filename
    error_message = "first_habitat should be the filename of local_file.habitat[0]."
  }

  assert {
    condition     = output.all_habitats == [for h in local_file.habitat : h.filename]
    error_message = "all_habitats should list every habitat's filename, in index order. Try local_file.habitat[*].filename."
  }
}

run "a_settlement_grows" {
  command = plan

  variables {
    habitat_count = 5
  }

  assert {
    condition     = length(output.all_habitats) == 5
    error_message = "With habitat_count = 5, all_habitats should hold 5 filenames."
  }

  assert {
    condition     = local_file.habitat[4].content == "Habitat 5 of 5\n"
    error_message = "The last of five habitats should say \"Habitat 5 of 5\\n\"."
  }
}
