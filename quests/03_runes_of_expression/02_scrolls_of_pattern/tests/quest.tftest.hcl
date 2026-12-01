# 🛡️ The Gatekeepers of Quest 3.2 — don't edit me.

run "the_scroll_renders" {
  command = plan

  assert {
    condition     = templatefile("${path.module}/templates/bulletin.tftpl", { station = "Gale", sol = 7, readings = { ch4 = 12 } }) == "=== Bulletin of Gale, sol 7 ===\nCH4: 12\n=== end of bulletin ===\n"
    error_message = "Rendered with station = \"Gale\", sol = 7, readings = { ch4 = 12 }, the template should give \"=== Bulletin of Gale, sol 7 ===\\nCH4: 12\\n=== end of bulletin ===\\n\". Got: ${jsonencode(templatefile("${path.module}/templates/bulletin.tftpl", { station = "Gale", sol = 7, readings = { ch4 = 12 } }))}"
  }
}

run "the_bulletin_is_posted" {
  command = plan

  assert {
    condition     = local_file.bulletin.content == "=== Bulletin of Jezero, sol 42 ===\nAR: 19\nCO2: 953\nO2: 1.4\n=== end of bulletin ===\n"
    error_message = "The bulletin's content should be the rendered template. Got: ${jsonencode(local_file.bulletin.content)}"
  }
}

run "another_station_posts" {
  command = plan

  variables {
    station  = "Olympus"
    sol      = 100
    readings = { n2 = 270 }
  }

  assert {
    condition     = local_file.bulletin.content == "=== Bulletin of Olympus, sol 100 ===\nN2: 270\n=== end of bulletin ===\n"
    error_message = "The bulletin should pass var.station, var.sol and var.readings to the template. Got: ${jsonencode(local_file.bulletin.content)}"
  }
}
