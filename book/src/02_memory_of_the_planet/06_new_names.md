# ⚔️ 2.6 — New Names

> *"The first settlers named things p1, dome_a, thing. You may rename them — but tell the Memory first, or it will believe the old things died and tear them down."*

## ⚡ The Concept

### Renaming is destroying (unless you say otherwise)

The state knows resources by **address**. Rename `local_file.dome_a` to `local_file.dome["north"]` in your code, and the Engine sees: `dome_a` is in state but not in the config → **destroy**; `dome["north"]` is in the config but not in state → **create**. For a file that's a blip. For a database, it's a disaster.

### `moved` blocks

```hcl
moved {
  from = local_file.dome_a
  to   = local_file.dome["north"]
}
```

A `moved` block tells the Engine: "whatever is in state at `from` is now called `to`". The plan shows

```
  # local_file.dome_a has moved to local_file.dome["north"]
```

and, if the configuration is otherwise identical, **no changes**. If the new code differs in some argument, you get an ordinary update or replacement *at the new address*: so a refactor should produce exactly the same arguments.

Moves you can express:

| From → to | Example |
|---|---|
| rename | `random_pet.p1` → `random_pet.keeper` |
| into `count` / `for_each` | `local_file.dome_a` → `local_file.dome["north"]` |
| between keys | `local_file.dome["n"]` → `local_file.dome["north"]` |
| into or out of a module | `local_file.x` → `module.settlement.local_file.x` (Chapter 5) |

Not possible: changing the resource **type** (`local_file` → `local_sensitive_file`). From 1.8 on, some providers support that with a `moved` across types; most don't.

### `for_each`, in one paragraph

The new code uses `for_each` (Chapter 4 teaches it properly): one block, many instances, one per key of a map or set. Inside, `each.key` is the current key. The instances' addresses are `type.name["key"]`. That's all you need here.

```hcl
resource "local_file" "dome" {
  for_each = toset(["north", "south"])
  filename = "${path.module}/out/domes/${each.key}.txt"
  …
}
```

### Keep them or delete them?

After everyone has applied the refactor, `moved` blocks are no-ops. In your own root module you can delete them after a while. In a **shared module** keep them, possibly forever: every caller who hasn't upgraded yet still needs them.

### How a reviewer checks a refactor

Apply the *old* code, switch to the *new* code, plan: the plan must show only moves (and intended changes), **zero destroys**. In CI: `terraform plan -out=p` then `terraform show -json p | jq '.resource_changes[].change.actions'`. That's what the Oracle of this quest does, with `legacy/main.tf` as the old code.

<div class="compare">

🦀 **Rust:** renaming a public item breaks your users, so you leave `pub use new_name as old_name;` (or `#[deprecated]`) behind for a while.
🔴 **Terraform:** renaming a resource "breaks" the state, so you leave `moved { from = old, to = new }` behind for a while. The compiler (plan) then sees through the rename.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Crossed wires.** Moving `p1` to `keeper["south"]` is valid HCL, but the south dome's content would then change → replacement. The plan tells you.
- **`plan -detailed-exitcode` returns 2 for a moves-only plan**: moves *are* changes to the state. Check the actions instead.
- **Quotes in addresses:** inside HCL, `local_file.dome["north"]` needs no extra quoting; on the command line it does: `'local_file.dome["north"]'`.
- **Chains are fine:** `a → b` and later `b → c` work, even for someone still at `a`.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/02_memory_of_the_planet/06_new_names`

The ritual has been rewritten with good names and `for_each`. Add five `moved` blocks so that, against the legacy memory, the plan destroys and creates nothing. Run `just quest` first: the Oracle lists every DESTROY and CREATE it would do. Pair them up.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `moved { from = OLD_ADDR  to = NEW_ADDR }` (Terraform 1.1+)
- plan: `# old has moved to new`
- `for_each` instance address: `type.name["key"]`
- refactor check: zero `delete` in `.resource_changes[].change.actions`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the pairs</summary>

Read `legacy/main.tf` and `main.tf` side by side. `dome_a` writes `north.txt`; who writes `north.txt` now? And whose keeper does the north dome mention?

</details>
<details class="hint"><summary>Hint 2 — one of them</summary>

```hcl
moved {
  from = random_pet.p1
  to   = random_pet.keeper["north"]
}
```

Four more: `p2`, `dome_a`, `dome_b`, `thing`.

</details>
