# 🛡️ The Gatekeepers of Quest 6.0 — don't edit me.

run "the_sky_is_read_while_scrying" {
  # Only a plan: a data source is read during plan, so its values are already known.
  command = plan

  assert {
    condition     = data.local_file.survey.content == file("${path.module}/survey/sites.json")
    error_message = "data.local_file.survey should read survey/sites.json."
  }

  assert {
    condition     = output.recommended == "Utopia Planitia"
    error_message = "recommended should come from the survey (\"Utopia Planitia\"). Got: \"${output.recommended}\""
  }

  assert {
    condition     = output.site_count == 3
    error_message = "The survey lists 3 sites. site_count is ${output.site_count}."
  }
}

run "orders_are_written_and_the_survey_survives" {
  command = apply

  assert {
    condition     = local_file.landing_orders.content == "Land at Utopia Planitia. Survey by Orbiter Hesperus.\n"
    error_message = "Unexpected landing orders: \"${local_file.landing_orders.content}\""
  }

  assert {
    condition     = endswith(local_file.landing_orders.filename, "out/landing_orders.txt")
    error_message = "landing_orders should be written to out/landing_orders.txt."
  }

  assert {
    condition     = fileexists("${path.module}/survey/sites.json")
    error_message = "The survey file is gone! Data sources only READ; never manage a file you don't own with a resource."
  }
}
