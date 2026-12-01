# ⚔️ 1.5 — Open Questions

> *"A ritual that only works for one colony is a souvenir. A ritual with open questions is a tool."*

## ⚡ The Concept

### Declaring variables

**Input variables** are a module's parameters:

```hcl
variable "colony_name" {
  description = "Name of the colony."
  type        = string
}

variable "crew_size" {
  description = "How many people landed."
  type        = number
  default     = 4
}
```

- No `default` → **required**: Terraform refuses to plan until it gets a value (and asks interactively if you run it by hand).
- `type` is a constraint: values are converted to it if possible, rejected otherwise. Chapter 1.6 goes deeper.
- `description` is documentation for whoever calls your module. Always write one.

Use a variable as `var.<name>`:

```hcl
output "banner" {
  value = "${var.colony_name} has ${var.crew_size} souls"
}
```

Convention: put variables in `variables.tf` and outputs in `outputs.tf`. Terraform doesn't care, humans do.

### Giving values

From weakest to strongest (later wins):

1. the `default` in the declaration
2. environment variables: `export TF_VAR_crew_size=9`
3. `terraform.tfvars`, then `*.auto.tfvars` files (auto-loaded)
4. `-var-file=colony.tfvars` and `-var 'crew_size=9'` on the command line

Chapter 6 explores tfvars files and environments. In tests, a `variables { }` block sets them.

<div class="compare">

🦀 **Rust:** `fn banner(colony_name: &str, crew_size: u32)` — parameters with types; defaults don't exist, so you'd use `Option` or a builder.
🔴 **Terraform:** `variable` blocks with `type` and optional `default`. A module is like a function whose parameters are its variables and whose return values are its outputs.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Variables are constants for one run.** You can't assign to `var.x`. For derived values, use `locals` (Chapter 3).
- **No expressions in `default`.** `default = var.other` is not allowed; defaults must be literal values.
- **The command line speaks strings.** `-var crew_size=5` arrives as `"5"`. Only a `type = number` turns it into a number.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/01_landfall/05_open_questions`

❌ Doesn't validate: `main.tf` refers to three undeclared variables. Declare them in `variables.tf`, with types, defaults and descriptions.

Then try it by hand: `terraform plan` (it asks for the colony name!), `terraform plan -var colony_name=Olympus -var crew_size=7`.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `variable "n" { description = "…"  type = string  default = "…" }`
- `var.n` to read it · no default = required
- `-var n=v` · `-var-file=f.tfvars` · `terraform.tfvars` · `TF_VAR_n`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1</summary>

Three `variable` blocks. Only `colony_name` has no `default`.

</details>
<details class="hint"><summary>Hint 2 — the last Gatekeeper</summary>

It passes `"5"` (a string) and expects the number `5` back. That only works with `type = number` on `crew_size`.

</details>
