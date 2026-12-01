# ⚔️ 1.7 — Echoes

> *"What the ritual makes, it keeps to itself — unless you ask it to echo. And some echoes must only be whispered."*

## ⚡ The Concept

### Output values

```hcl
output "report_path" {
  description = "Where the weather report was written."
  value       = local_file.weather.filename
}
```

Outputs are a module's return values. They are:

- printed after `terraform apply`, and shown with `terraform output` (or `terraform output -raw report_path` for scripts, `-json` for everything);
- how a **child module** hands values to its parent (Chapter 5);
- readable by *other* configurations via remote state (Chapter 6).

### Known after apply

Some attributes only exist once the resource is created: IDs from a cloud API, a checksum of the file's content. In a plan they show as `(known after apply)`. An output that uses them is also unknown until apply. That's why this quest's Gatekeepers use `command = apply`.

### Sensitive values

```hcl
output "airlock_code" {
  value     = random_password.airlock.result
  sensitive = true
}
```

Some attributes are marked **sensitive** by their provider (passwords, private keys). Terraform tracks that mark through every expression, and refuses to output a sensitive value unless you explicitly say `sensitive = true`. The value is then shown as `(sensitive value)` in plans and apply output. `terraform output airlock_code` still reveals it on purpose.

<div class="pitfall">

⚠️ **Sensitive is not secret.** The real value is still stored in plain text in the **state file**. That's why state belongs in a protected backend (Chapter 6), never in git.

</div>

<div class="compare">

🦀 **Rust:** a function's return value; `#[derive(Debug)]` with a redacted field for secrets.
🔴 **Terraform:** `output` blocks are the return values; `sensitive = true` is the redaction — in the logs, not in the memory.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **"Output refers to sensitive values"** — not a bug, a guard. Add `sensitive = true` (or don't output the secret at all).
- **Outputs of the root module only show up after apply.** `terraform output` on a fresh folder says there are none.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/01_landfall/07_echoes`

Add four outputs: the report's path and checksum, the temperature (with a description) and the airlock code (whispered). Afterwards apply it yourself and try `terraform output`, `terraform output -raw airlock_code` and `terraform output -json`.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `output "n" { value = …  description = "…"  sensitive = true }`
- `terraform output` · `terraform output -raw n` · `terraform output -json`
- `(known after apply)` — needs `command = apply` in tests

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — attribute names</summary>

`local_file.weather.filename`, `local_file.weather.content_sha256`, `random_integer.temperature.result`, `random_password.airlock.result`.

</details>
<details class="hint"><summary>Hint 2 — the refusal</summary>

The Engine says the output "refers to sensitive values". Add `sensitive = true` to that output block.

</details>
