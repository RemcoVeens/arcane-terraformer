# ⚔️ 3.3 — Forks in the Dust

> *"Clear skies, and the colony works. A storm, and it hides. The ritual must know which world it wakes up in — and sometimes the wisest answer is to say nothing at all."*

## ⚡ The Concept

### The conditional expression

```hcl
orders = var.storm_level >= 3 ? "seal the domes" : "carry on"
```

`condition ? true_value : false_value` — an *expression*, so it can appear anywhere a value can: in a local, an argument, an output, inside `${ }`. The condition must be a `bool`. Combine conditions with `&&`, `||` and `!`.

### Both branches must have one type

The Engine has to know the result's type without knowing the condition. So both branches must be convertible to a common type:

```hcl
var.on ? 5 : "none"          # OK: 5 converts to "5", result is a string
var.on ? ["a", "b"] : "none" # ✗ Inconsistent conditional result types
var.on ? ["a", "b"] : []     # OK: a list either way
```

### `null`: "as if I never wrote it"

Setting an argument to `null` is the same as leaving it out: the provider's default applies. That makes `null` the tool for *optional* arguments:

```hcl
resource "local_file" "orders" {
  filename        = "…"
  content         = "…"
  file_permission = var.restricted ? "0600" : null   # null → provider default "0777"
}
```

Without this you would need two copies of the resource. This pattern is everywhere at work: `kms_key_id = var.encrypt ? aws_kms_key.k.arn : null`.

Variables can default to `null` too (`default = null`), meaning "not given". Check with `var.x == null` or `var.x != null`.

<div class="compare">

🦀 **Rust:** `let orders = if level >= 3 { "seal" } else { "carry on" };` — and both arms must have the same type there as well. `null` plays the role of `None` passed to a builder: "use your default".
🔴 **Terraform:** `level >= 3 ? "seal" : "carry on"`, and `arg = cond ? value : null`.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **`null` is not `""`.** An empty string *is* a value: `file_permission = ""` is an invalid permission, not "the default".
- **`"${…}"` around null fails.** You can't interpolate `null` into a string. Decide first (`var.x != null ? var.x : "…"`), then interpolate.
- **Empty lists and tuples.** `cond ? ["a"] : []` gives a *list*, while a bare `[]` literal is an empty *tuple*: `list == []` is `false` because the types differ. Compare with `length(x) == 0` instead.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/03_runes_of_expression/03_forks_in_the_dust`

First make the ritual valid again (the `actions` output). Then fill in the `orders` and `signature` locals with conditionals, and give `file_permission` a value only when the orders are restricted. The Gatekeepers try a calm sol, a storm, and the exact threshold.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `cond ? a : b` · `&&` `||` `!` · `==` `!=` `<` `>=`
- both branches → one common type
- `arg = cond ? value : null` — null means "not set"
- `variable "x" { default = null }` · `var.x == null`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — actions</summary>

The calm branch must be the same kind of thing as the storm branch: a list. An empty one.

</details>
<details class="hint"><summary>Hint 2 — the locals</summary>

`orders = var.storm_level >= 3 ? "..." : "..."`. For the signature, test `var.operator != null`.

</details>
<details class="hint"><summary>Hint 3 — file_permission</summary>

`file_permission = var.restricted ? "0600" : null`

</details>
