# ⚔️ 8.5 — The Sealed Vault

> *"A spoken password is a password the wind has heard. The Order's vaults open to words that no mage has ever said aloud — the Engine whispers them, once, to the lock."*

## ⚡ The Concept

### Never write a password down

A database needs a password, and that password must not be in your ritual, your `.tfvars` or git. Two good sources:

- **Generate it**: `random_password` (Chapter 1) — Terraform invents it once and remembers it in state.
- **Inject it**: a `variable` with `sensitive = true`, fed from the environment (`TF_VAR_db_password`) or a secret store by your pipeline.

```hcl
resource "random_password" "vault" {
  length  = 24
  special = false   # URLs and shells hate special characters
}

resource "docker_container" "vault" {
  # …
  env = [
    "POSTGRES_USER=colonist",
    "POSTGRES_PASSWORD=${random_password.vault.result}",
  ]
}
```

### Sensitivity flows

`random_password.result` is marked **sensitive** by its provider, and the mark travels with the value through every expression. Put it in a string, and the string is sensitive; put it in `env`, and the plan shows `env = (sensitive value)`. An output that contains it is refused until you confirm with `sensitive = true` (you met that in 1.7).

### What "sensitive" does *not* do

- **State** still holds the plain value (`terraform state pull | grep -i password`). Protect the state (Chapter 6).
- **Docker** knows it too: `docker inspect tfmars-vault` prints the environment, to anyone who may talk to the daemon. Real platforms have better channels — Docker Swarm secrets, Kubernetes secrets, AWS Secrets Manager — but the principle stays: the process needs the secret, so *something* hands it over.

### Ephemeral values and write-only arguments

Recent Terraform can keep a secret out of plan and state entirely:

- **Ephemeral resources** (Terraform ≥ 1.10): `ephemeral "random_password" "x" { length = 24 }` creates a value that exists only during one run and is never stored.
- **Write-only arguments** (Terraform ≥ 1.11): provider arguments that accept a value but never save it, conventionally named `*_wo`, e.g. `password_wo` on AWS's `aws_db_instance`, with a `password_wo_version` you bump to rotate it.

An ephemeral value may only go to places that won't store it: write-only arguments, provider configuration, other ephemeral things. The docker provider (v4.7) has **no** write-only arguments, so here we use the classic pattern: `random_password` + `sensitive`. Look for `_wo` arguments in your cloud provider's docs at work.

<div class="compare">

🦀 **Rust:** `secrecy::SecretString` — `Debug` prints `[REDACTED]`, but the bytes are still in memory, and `expose_secret()` gets them out on purpose.
🔴 **Terraform:** `sensitive` redacts plans and outputs, but the value is still in state, and `terraform output -raw dsn` gets it out on purpose.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **"Output refers to sensitive values"** — not a bug: add `sensitive = true` to the output.
- **`nonsensitive()`** removes the mark. It's a hole in the hull: only for values you *know* aren't secret (a hash, a length).
- **Special characters** in a password break connection URLs (`@`, `/`, `:`) and shells. `special = false` and a longer length is just as strong.
- **The `postgres` image only reads `POSTGRES_PASSWORD` on its first start**, when the data directory is empty. Change the password later and the database keeps the old one.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/08_living_planet/05_sealed_vault`

Seal the vault: generate the password, give it to PostgreSQL, and hand out the connection URL — without the Engine ever printing it. The container's healthcheck logs in *with the password*, so the vault only turns healthy when you got it right.

Afterwards: `terraform apply`, then `terraform output` (redacted) versus `terraform output -raw dsn` (revealed on purpose), and `psql "$(terraform output -raw dsn)"` if you have `psql`. Then `terraform destroy`.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `random_password { length  special }` → `.result` (sensitive)
- `variable "x" { sensitive = true }` + `TF_VAR_x=…` in the environment
- `output "x" { value = …  sensitive = true }` · `terraform output -raw x`
- `ephemeral "…" "…" {}` (≥ 1.10) · write-only `*_wo` arguments (≥ 1.11)
- secrets live in **state** in plain text — protect the state

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the password</summary>

Look at the `random_password` in this page's first example: it's exactly the one you need.

</details>
<details class="hint"><summary>Hint 2 — the refusal</summary>

The error message names the argument to add to the `dsn` output.

</details>
<details class="hint"><summary>Hint 3 — the environment</summary>

`env` already has two entries. Add a third, with `${random_password.vault.result}` interpolated after `POSTGRES_PASSWORD=`.

</details>
