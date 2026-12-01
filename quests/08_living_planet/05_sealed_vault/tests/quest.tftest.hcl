# 🛡️ The Gatekeepers of Quest 8.5 — don't edit me.
#
# (The error messages below never print the password itself.)

run "the_vault_is_sealed" {
  command = apply

  assert {
    condition     = random_password.vault.length == 24 && random_password.vault.special == false
    error_message = "random_password.vault should have length = 24 and special = false."
  }

  assert {
    condition     = contains(docker_container.vault.env, "POSTGRES_PASSWORD=${random_password.vault.result}")
    error_message = "The container's env should contain POSTGRES_PASSWORD=<random_password.vault.result>."
  }

  assert {
    condition     = output.dsn == "postgresql://colonist:${random_password.vault.result}@localhost:18085/colony"
    error_message = "dsn should be postgresql://colonist:<password>@localhost:18085/colony."
  }
}
