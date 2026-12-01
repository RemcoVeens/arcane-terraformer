# 🛡️ The Gatekeepers of Quest 5.6 — don't edit me.

run "the_local_sigils_answer" {
  command = apply

  assert {
    condition     = output.files == ["./out/relay.txt", "./out/vault.txt"]
    error_message = "Both local sigils should be called and write into out/. Got: ${jsonencode(output.files)}"
  }
}

run "the_archive_is_written" {
  command = plan

  assert {
    condition     = trimprefix(output.registry_source, "registry.terraform.io/") == "terraform-aws-modules/vpc/aws"
    error_message = "A registry source is <NAMESPACE>/<NAME>/<PROVIDER> (and optionally a hostname in front). Got: \"${output.registry_source}\""
  }

  assert {
    condition     = replace(output.registry_version, " ", "") == "~>5.2"
    error_message = "\"5.2.0 or any later 5.x, never 6.0\" is the pessimistic constraint with two parts. Got: \"${output.registry_version}\""
  }

  assert {
    condition     = output.git_source == "git::https://github.com/arcane-order/sigils.git//modules/habitat?ref=v2.1.0"
    error_message = "A git source is git::<URL>, then //<subfolder>, then ?ref=<tag>. Got: \"${output.git_source}\""
  }
}
