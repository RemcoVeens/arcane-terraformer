# ⚔️ 4.7 — Wards on the Gate

> *"A type says: this is a number. A ward says: this is a number a sane mage would ask for. Seventeen thousand souls in one dome is a number. It is not a sane one."*

## ⚡ The Concept

When one sigil raises fifty things, a bad input breaks fifty things — or worse, half of them. **Validate inputs at the gate**, before the Engine plans anything, with a message a human can act on.

### `validation`

```hcl
variable "capacity" {
  type = number

  validation {
    condition     = var.capacity >= 1 && var.capacity <= 500
    error_message = "Capacity must be from 1 to 500. Got ${var.capacity}."
  }
}
```

- `condition` must be `true` for valid values. Several `validation` blocks are allowed; each failing one reports its own message.
- `error_message` should say what's expected *and* what was given.
- Since Terraform 1.9, a condition may also refer to other variables (`var.max_capacity`), locals and data sources. Before that, only to the variable itself.
- Handy functions: `can(regex("^[a-z][a-z0-9-]{2,19}$", var.name))` — `can()` turns "this expression errors" into `false`; `contains(["a", "b"], var.x)`; `alltrue([for d in var.domes : d.capacity > 0])` for collections; `floor(x) == x` for whole numbers.

### `sensitive = true`

```hcl
variable "airlock_code" {
  type      = string
  sensitive = true
}
```

The value is shown as `(sensitive value)` in plans and logs, and everything computed from it is sensitive too (an output that uses it must say `sensitive = true`). As with outputs in 1.7: **it is still in the state file in plain text.**

### `nullable = false`

Every variable accepts `null` by default — a caller (often a parent module, Chapter 5) can pass `tags = null`, and then `var.tags` *is* null, default or not. `keys(null)` and friends fail. With `nullable = false`, passing `null` means "use the default" instead, and a variable without a default refuses `null` outright.

### Testing that something *fails*

The Gatekeepers prove that your wards refuse bad input with `expect_failures`:

```hcl
run "overcrowded_dome_is_refused" {
  command         = plan
  variables { capacity = 501 }
  expect_failures = [var.capacity]
}
```

The run passes only if `var.capacity`'s validation *fails*. If nothing fails: *"Missing expected failure"*.

<div class="compare">

🦀 **Rust:** the newtype pattern: `struct Capacity(u16); impl TryFrom<f64> for Capacity { … }` — invalid values never get past the constructor. `#[should_panic]` is `expect_failures`.
🔴 **Terraform:** a `validation` block is that `TryFrom` for a variable — it runs before planning, and the error message is your `Err`.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **`regex()` without `can()`** errors when there's no match, with an ugly message. `can(regex(...))` returns false instead.
- **Sensitive is not secret** — state, again. And `nonsensitive()` exists, but think hard before you use it.
- **No `for_each` over secrets.** Sensitive values can't be used as `for_each` arguments: instance keys appear in every plan and address.
- **Validate the meaning, not the type.** `type = number` already rejects `"abc"`. Use validation for ranges, formats and allowed values.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/04_multiplying_sigil/07_wards`

Ward the four inputs: a well-formed dome name, a whole capacity from 1 to 500, a sensitive airlock code of at least 8 characters, and tags that are never null. Then try `terraform plan -var capacity=12.5 -var dome_name=X -var airlock_code=x` and read the refusals.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `validation { condition = …  error_message = "…" }` — several allowed
- `can(regex("^…$", var.x))` · `contains([…], var.x)` · `alltrue([for … : …])` · `floor(x) == x`
- `sensitive = true` — redacted in output, **not** in state
- `nullable = false` — `null` means "use the default"
- tests: `expect_failures = [var.x]`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the name</summary>

Start with a letter, then 2 to 19 more characters from `a-z`, `0-9` and `-`: `^[a-z][a-z0-9-]{2,19}$`. Wrap `regex()` in `can()`.

</details>
<details class="hint"><summary>Hint 2 — the capacity</summary>

Three conditions joined with `&&`: at least 1, at most 500, and `floor(var.capacity) == var.capacity`.

</details>
<details class="hint"><summary>Hint 3 — code and tags</summary>

The code: `sensitive = true` plus a validation on `length(var.airlock_code)`. The tags: one line, `nullable = false`.

</details>
