# ⚔️ 1.8 — The Order of the Glyphs

> *"Every Terraformer's rituals look the same. Not out of vanity: so that any Terraformer can read any ritual at 3 a.m. while the dome is leaking."*

## ⚡ The Concept

### `terraform fmt`

There is exactly one canonical layout for HCL: two-space indentation, aligned `=` signs within a group of arguments, a blank line between blocks. `terraform fmt` rewrites your files into it.

```bash
terraform fmt              # format *.tf in this folder (prints changed files)
terraform fmt -recursive   # …and all subfolders
terraform fmt -check -diff # change nothing, fail if something would change (for CI)
```

Every quest's first gate is `fmt -check`. Make it a habit: run `terraform fmt` before every commit, or let your editor do it on save.

<div class="compare">

🦀 **Rust:** `cargo fmt` / `cargo fmt --check` · 🔴 **Terraform:** `terraform fmt` / `terraform fmt -check`. Same philosophy: no style debates, ever.

</div>

### `terraform validate`

Checks the configuration **without touching anything** and without needing variable values: syntax, references to things that exist, argument names that exist in the provider's schema, types that fit.

```text
Error: Unsupported argument
  on main.tf line 17, in resource "local_file" "beacon":
  17:   contnet = "beep..."
An argument named "contnet" is not expected here. Did you mean "content"?
```

Read the whole message: file, line, block, and often a "Did you mean". `validate` needs `init` first (it needs the providers' schemas).

<div class="compare">

🦀 **Rust:** `cargo check` — types and names, no running · 🔴 **Terraform:** `terraform validate`. And `terraform plan` is a bit like running your tests: it needs real values and asks the providers.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Arguments vs. attributes.** `filename` is an *argument* you set; it's also readable as an attribute. `file_name` is neither. When unsure, check the provider docs on the Terraform Registry: "Argument Reference" and "Attributes Reference".
- **fmt doesn't fix mistakes**, only layout. And it can't format a file that doesn't parse.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/01_landfall/08_order_of_glyphs`

❌ Messy and broken. Run `terraform fmt`, then fix the two mistakes `terraform validate` reports.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `terraform fmt` · `fmt -recursive` · `fmt -check -diff`
- `terraform validate` (after `init`)
- Registry docs: *Argument Reference* = what you set, *Attributes Reference* = what you can read

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1</summary>

After `terraform fmt`, run `terraform init` and `terraform validate` in the folder. The first error has a "Did you mean".

</details>
<details class="hint"><summary>Hint 2</summary>

The second error is in the output: the attribute is called `filename`, not `file_name`.

</details>
