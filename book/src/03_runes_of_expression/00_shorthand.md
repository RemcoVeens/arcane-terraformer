# ⚔️ 3.0 — The Mage's Shorthand

> *"The apprentice writes the same incantation three times, and on the third day it says something else. The mage writes it once, gives it a name, and speaks the name."*

## ⚡ The Concept

### Locals

A `locals` block gives names to expressions:

```hcl
locals {
  slug    = lower(replace(var.colony, " ", "-"))   # "Ares Prime" → "ares-prime"
  prefix  = "${local.slug}-sol-${var.sol}"         # locals can use other locals
  log_dir = "${path.module}/out"
}

resource "local_file" "dust_log" {
  filename = "${local.log_dir}/${local.prefix}-dust.log"
}
```

- Declared in a `locals` block (plural), read as `local.<name>` (singular). You may have several `locals` blocks; the names are shared across the whole module.
- A local is computed from variables, resources, other locals and functions. The Engine works out the order itself, just like with resources — the order of the lines doesn't matter, but a cycle (`a` uses `b` uses `a`) is an error.
- Locals are **private** to the module: callers can't set them (that's what variables are for) and can't read them (that's what outputs are for).

### When to make a local

- **DRY:** the same expression appears twice. The day someone changes one copy and not the other, you get *drift* — two things that should agree, and don't.
- **Naming:** a long expression deserves a name that says *what* it is. `local.is_production` reads better than `var.env == "prod" && !var.sandbox`, everywhere it's used.
- **Derived values:** naming conventions, common tags, computed paths. At work you'll see `locals { common_tags = { team = …, env = … } }` in almost every module.

Don't wrap *every* value in a local, though. `local.region = var.region` is just noise.

<div class="compare">

🦀 **Rust:** `let slug = colony.to_lowercase().replace(' ', "-");` — an immutable binding, computed once, used many times.
🔴 **Terraform:** `locals { slug = lower(replace(var.colony, " ", "-")) }` — the same idea. Locals are immutable too: there is no `local.x = local.x + 1`.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **`locals` vs `local`.** The block is `locals { … }`; the reference is `local.name`. `locals.name` is an error.
- **Locals aren't inputs.** You can't pass `-var slug=…` for a local. If callers should be able to change it, it's a variable (perhaps with a default).
- **Changing a local that feeds a filename** changes the resource's identity: the Engine plans to *replace* the file (`-/+`). Expressions are cheap; renaming real infrastructure is not.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/03_runes_of_expression/00_shorthand`

Three log files build the same name and banner three times — and one copy has already drifted. Introduce `local.slug`, `local.prefix`, `local.banner` and `local.log_dir`, and rewrite the resources to use them. The Gatekeepers check the values (also with another colony and sol); the Oracle counts that `replace(` and `upper(` each appear only once.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `locals { name = expr }` · reference `local.name`
- locals may use variables, resources, other locals, functions — any order, no cycles
- `lower()` `upper()` `replace(str, find, with)` · `"${path.module}/out"`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — where to start</summary>

Look at the three `filename`s and find the part that's the same in all of them (well, *should* be). That's `local.slug` and `local.prefix`. The part between `[` and `]` in the contents is `local.banner`.

</details>
<details class="hint"><summary>Hint 2 — the locals</summary>

```hcl
locals {
  slug    = lower(replace(var.colony, " ", "-"))
  prefix  = "${local.slug}-sol-${...}"
  banner  = "[${...} · SOL ${...}]"
  log_dir = "..."
}
```

</details>
<details class="hint"><summary>Hint 3 — the resources</summary>

`filename = "${local.log_dir}/${local.prefix}-gas.log"` and `content = "${local.banner} gas log opened\n"` — likewise for the other two.

</details>
