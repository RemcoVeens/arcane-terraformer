# 🛡️ The Gatekeepers of Quest 8.4 — don't edit me.
#
# Both runs share one state: the second run changes the visitor, which
# replaces the scribe container — but not the volume.

run "ilya_visits" {
  command = apply

  assert {
    condition     = output.visitors == tolist(["Ilya"])
    error_message = "The first scribe should remember only Ilya. Got: ${jsonencode(output.visitors)}"
  }
}

run "noor_visits_a_new_scribe" {
  command = apply

  variables {
    visitor = "Noor"
  }

  assert {
    condition     = output.visitors == tolist(["Ilya", "Noor"])
    error_message = "A new scribe should still find Ilya in the archive: expected [\"Ilya\",\"Noor\"], got ${jsonencode(output.visitors)}. Is /data a mounted volume?"
  }

  assert {
    condition     = docker_volume.archive.name == "tfmars-archive"
    error_message = "The volume should be named tfmars-archive."
  }

  assert {
    condition     = try(one([for m in docker_container.scribe.mounts : m if m.target == "/data"]).type, "") == "volume"
    error_message = "The scribe should have a mounts block with type = \"volume\" and target = \"/data\"."
  }
}
