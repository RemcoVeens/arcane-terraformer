# ⚔️ 5.4 — A Circle of Sigils

> *"She did not draw the sigil three times. She drew it once, inside a circle, and named the three places it should stand."*

## ⚡ The Concept

`count` and `for_each` (Chapter 4) work on `module` blocks exactly as on resources. Every instance gets its own copy of every resource inside.

### `for_each` — one instance per key

```hcl
module "dome" {
  source   = "./modules/dome"
  for_each = var.domes            # a map (or a set of strings)

  name = each.key
  size = each.value.size
}
```

Now `module.dome` is a **map of instances**:

| Expression | Value |
|---|---|
| `module.dome["hearth"].path` | one instance's output |
| `module.dome` | `{ forge = {…}, hearth = {…}, orchard = {…} }` |
| `{ for k, d in module.dome : k => d.path }` | a map of paths |
| `[for d in module.dome : d.capacity]` | a list of capacities |

In state, the resources live at `module.dome["hearth"].local_file.dome`.

### `count` — the conditional module

The classic use of `count` on a module is *on/off*:

```hcl
module "beacon" {
  source = "./modules/beacon"
  count  = var.beacon_enabled ? 1 : 0
  # …
}
```

`module.beacon` is then a **list** of zero or one instances. `module.beacon[0].path` fails when the list is empty; the safe way is a splat plus `one()`:

```hcl
output "beacon_path" {
  value = one(module.beacon[*].path)   # the path, or null if there is no beacon
}
```

### `for_each` or `count`?

The same rule as for resources: **`for_each` for collections, `count` only for on/off.** With `count = length(list)`, removing the first element shifts every index and the Engine rebuilds all instances after it. With `for_each`, each instance is tied to its key.

<div class="compare">

🦀 **Rust:** `let domes: HashMap<_, _> = specs.iter().map(|(k, s)| (k, dome(k, s.size))).collect();` and `let beacon: Option<Beacon> = enabled.then(|| beacon(msg));`
🔴 **Terraform:** `for_each` builds the map of module instances; `count = cond ? 1 : 0` builds the `Option` — and `one(module.beacon[*].path)` is `beacon.map(|b| b.path)`.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Keys must be known at plan time.** `for_each = toset([random_pet.x.id])` fails: the key would only be known after apply. Use names you write down.
- **Renaming a key = destroy + create** of every resource in that instance. Use a `moved` block (quest 5.7) to rename safely.
- **`sum([])` is an error** — summing an empty list has no answer. If a collection may be empty, guard it, e.g. `sum(concat([0], [...]))`.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/05_sigils_of_the_order/04_many_sigils`

Build one dome per entry of `var.domes` with `for_each`, a beacon only when `var.beacon_enabled` with `count`, and three outputs that read across the instances: a map of paths, the total capacity, and the beacon's path (or `null`). The Gatekeepers also cast it with a single dome and the beacon off.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `for_each = var.map` → `module.x["key"].out` · all: `{ for k, m in module.x : k => m.out }`
- `count = cond ? 1 : 0` → `module.x[0].out` · safe: `one(module.x[*].out)`
- State address: `module.x["key"].<type>.<name>` / `module.x[0].<type>.<name>`
- `sum(list)` · `keys(map)` · `length(x)`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the domes</summary>

`for_each = var.domes`, then `name = each.key` and `size = each.value.size`. Don't forget `source` and `out_dir`.

</details>
<details class="hint"><summary>Hint 2 — the beacon</summary>

`count = var.beacon_enabled ? 1 : 0`. The message is a template string: `"${length(var.domes)} domes stand"`.

</details>
<details class="hint"><summary>Hint 3 — the outputs</summary>

`{ for name, dome in module.dome : name => dome.path }`, `sum([for dome in module.dome : dome.???])` and `one(module.beacon[*].???)`.

</details>
