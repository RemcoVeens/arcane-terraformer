# 🛡️ The Gatekeepers of Quest 8.7 — don't edit me.

variables {
  outposts = {
    east = "Outpost East: water found."
    west = "Outpost West: rover stuck again."
  }
}

run "the_signposts_point" {
  command = apply

  assert {
    condition     = sort(keys(output.urls)) == tolist(["east", "west"])
    error_message = "urls should have one entry per outpost (east, west). Got: ${jsonencode(output.urls)}"
  }

  assert {
    condition     = alltrue([for url in values(output.urls) : can(regex("^http://127\\.0\\.0\\.1:[0-9]+$", url))])
    error_message = "Every url should look like http://127.0.0.1:<port>. Got: ${jsonencode(output.urls)}"
  }

  assert {
    condition     = output.urls["east"] != output.urls["west"]
    error_message = "Two outposts can't share one host port. Got: ${jsonencode(output.urls)}"
  }

  assert {
    condition     = module.outpost["west"].name == "tfmars-outpost-west"
    error_message = "The west outpost's container should be named tfmars-outpost-west."
  }
}
