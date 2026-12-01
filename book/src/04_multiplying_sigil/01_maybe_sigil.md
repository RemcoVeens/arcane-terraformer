# ⚔️ 4.1 — The Maybe-Sigil

> *"Some sigils should only glow when the storm comes. A wise mage does not write two rituals — she writes one, with a question in it."*

## ⚡ The Concept

### Zero or one

Terraform has no `if` around a resource. Instead you ask for **zero or one** of it:

```hcl
resource "local_file" "storm_shield" {
  count = var.storm_season ? 1 : 0
  # ...
}
```

`cond ? a : b` is the **conditional expression** — Rust's `if cond { a } else { b }`. Both sides must have the same type.

This is the classic Terraform pattern for optional things: a bastion host only in dev, a backup bucket only in prod, a DNS record only when a domain is given. (`count = var.storm_season` alone is a type error: `count` wants a number, and Terraform never converts a bool to a number.)

### Referencing something that may not exist

`local_file.storm_shield` is now a list of 0 or 1 elements. `local_file.storm_shield[0]` is an **error** when the list is empty. Three ways to deal with that:

```hcl
# 1. guard with the same condition
var.storm_season ? local_file.storm_shield[0].filename : "none"

# 2. one(): the single element of a 0-or-1 list, or null when it's empty
one(local_file.storm_shield[*].filename)

# 3. try(): fall back when the expression fails
try(local_file.storm_shield[0].filename, "none")
```

`one()` is made for exactly this case and fails loudly if the list ever has two elements. It returns `null` for an empty list, and `null` means "absent" in Terraform: an output that is `null` simply isn't shown, an argument set to `null` is as if you didn't write it.

<div class="compare">

🦀 **Rust:** `let shield: Option<Shield> = storm_season.then(|| Shield::raise());` and then `shield.map(|s| s.filename)`.
🔴 **Terraform:** `count = cond ? 1 : 0` is the `Option`; `one(res[*].attr)` is the `.map()`, with `null` as `None`.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Unknown conditions.** The condition must be known at plan time. `count = random_integer.x.result > 3 ? 1 : 0` fails with *"Invalid count argument"*: the Engine must know how many instances to plan before it creates anything.
- **`try()` hides real errors.** A typo inside `try(...)` also falls back silently. Prefer the guard or `one()`.
- **Flipping the switch destroys.** `storm_season = false` again unmakes the shield. That's the point here — but think twice before you put a database behind a boolean.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/04_multiplying_sigil/01_maybe_sigil`

`terraform validate` refuses the ritual: fix the `count`. Then make the dome name its shield (or say `none`), and output the shield's path — or `null`. The Gatekeepers cast it in calm weather, in a storm, and in calm weather again.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `count = var.enabled ? 1 : 0` — optional resource
- `cond ? a : b` — conditional expression
- `one(res[*].attr)` — the attribute, or `null` if there are zero instances
- `try(expr, fallback)` — `fallback` when `expr` fails

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — validate's complaint</summary>

*"number required, but have bool"*. Turn the bool into a number yourself: `var.storm_season ? 1 : 0`.

</details>
<details class="hint"><summary>Hint 2 — the dome's content</summary>

Put a conditional expression inside the `${ }`: `${var.storm_season ? <the shield's filename> : "none"}`. The shield's filename is `local_file.storm_shield[0].filename` — safe here, because that branch is only evaluated when the shield exists.

</details>
<details class="hint"><summary>Hint 3 — the output</summary>

`one()` of the splat of the shield's filenames.

</details>
