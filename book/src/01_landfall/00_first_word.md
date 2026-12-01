# ⚔️ 1.0 — The First Word

> *"Before you shape a world, you greet it. The planet is listening — but only to what is written down."*

## ⚡ The Concept

### What Terraform is

Terraform reads **configuration files** (`*.tf`, written in a language called **HCL**) that describe the infrastructure you want: servers, networks, DNS records, databases — or, in this course, files, random names and Docker containers. Then it makes reality match the description.

A folder of `.tf` files is a **module**. The folder you run `terraform` in is the **root module**. Terraform reads *every* `.tf` file in that folder as one big configuration — file names don't matter, they're just for humans.

### Your first block

```hcl
output "greeting" {
  value = "Hello, world"
}
```

- `output` is the **block type**.
- `"greeting"` is the block's **label** — its name.
- `value = "..."` is an **argument**.

An **output** is a value the configuration hands back when it runs. You'll meet them properly in quest 1.7; today it's simply the thing the Gatekeepers look at.

### The Gatekeepers: `terraform test`

Every quest folder has a `tests/` folder with `*.tftest.hcl` files. They are written in HCL too:

```hcl
run "the_first_word" {
  command = plan

  assert {
    condition     = output.greeting == "Hello, world"
    error_message = "Wrong greeting!"
  }
}
```

`terraform test` executes each `run` block — here a **plan** (look, don't touch) — and checks each `assert`. You'll learn to write these yourself in Chapter 7. Until then: read them, they're the precise spec of every quest.

<div class="compare">

🦀 **Rust:** `cargo test` + `assert_eq!` · 🔴 **Terraform:** `terraform test` + `assert { condition = … }`. Same idea: the test is the contract.

</div>

### The quest runner

`just quest` runs five gates on your current quest: **fmt → init → validate → test → check**. You'll see which gate stopped you and why. When everything is green, the next quest opens.

## ⚠️ Pitfalls

<div class="pitfall">

- **Exact text.** The Gatekeepers compare strings exactly: capitals, commas and the `!` matter.
- **Run from the repository root.** `just quest` works anywhere inside the repo; raw `terraform` commands must be run *inside* a quest folder.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/01_landfall/00_first_word`

Change the output so the planet hears: `Hello, Mars!` — then run `just quest`.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `block_type "label" { argument = value }`
- `output "name" { value = … }`
- `just quest` — check · `just book` — read · `just edit` — open in Zed · `just rank` — XP

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1</summary>

Replace `"TODO"` with the exact greeting, in double quotes.

</details>
