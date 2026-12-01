# ⚔️ 4.2 — Domes with Names

> *"Habitat one, habitat two, habitat three. On the fourth day nobody remembers which one has the greenhouse. Name your domes."*

## ⚡ The Concept

### `for_each`

`for_each` makes one instance per element of a **map** or a **set of strings**, and keys each instance by that element instead of by a number:

```hcl
variable "domes" {
  type    = map(number)
  default = { olympus = 120, tharsis = 80 }
}

resource "local_file" "dome" {
  for_each = var.domes

  filename = "${path.module}/out/dome-${each.key}.txt"
  content  = "${each.key} holds ${each.value}\n"
}
```

Inside the block:

| | over a map | over a set |
|---|---|---|
| `each.key` | the map key (`"olympus"`) | the element |
| `each.value` | the map value (`120`) | the element (same as `each.key`) |

The instances are addressed by key:

```
local_file.dome["olympus"]
local_file.dome["tharsis"]
```

And the resource itself is now a **map** of instances: `local_file.dome["olympus"].filename`, `keys(local_file.dome)`, `length(local_file.dome)`, or `{ for name, d in local_file.dome : name => d.filename }`. (The splat `[*]` does *not* work on a map. Use a `for` expression.)

### Lists → sets with `toset()`

`for_each` refuses a **list**: a list can hold duplicates and its identity is its position, which is exactly what `for_each` wants to get away from. Convert it:

```hcl
for_each = toset(var.beacon_hills)   # ["arsia", "pavonis", "arsia"] → {"arsia", "pavonis"}
```

Duplicates vanish, order is gone (sets are iterated sorted), and every element must be a string.

<div class="compare">

🦀 **Rust:** `count` is a `Vec<T>` (identity = index); `for_each` is a `BTreeMap<String, T>` (identity = key). `toset()` is `.into_iter().collect::<BTreeSet<_>>()`.
🔴 **Terraform:** in state, `local_file.dome["olympus"]` is a separate object with its own life. Change tharsis's capacity and only tharsis is touched.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **`count` and `for_each` together:** not allowed. Pick one.
- **Keys must be known at plan time.** `for_each = toset([random_pet.x.id])` fails: the Engine must know the *keys* before creating anything. The *values* may be unknown.
- **No sensitive keys.** A sensitive value can't be a `for_each` key (keys show up in addresses, which are printed everywhere).

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/04_multiplying_sigil/02_named_domes`

Raise one dome per entry of `var.domes` and one beacon per hill of `var.beacon_hills`, then output olympus's filename and the list of dome names. After it passes: `terraform apply`, then change tharsis's capacity in the variable's default and `terraform plan` — only `local_file.dome["tharsis"]` changes.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `for_each = var.a_map` · `for_each = toset(var.a_list)`
- `each.key` · `each.value`
- Address: `type.name["key"]`
- `keys(res)` · `values(res)` · `length(res)` · `{ for k, r in res : k => r.attr }`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the domes</summary>

`for_each = var.domes`; `each.key` is the name, `each.value` the capacity.

</details>
<details class="hint"><summary>Hint 2 — the beacons</summary>

`for_each = toset(var.beacon_hills)`. Over a set, `each.key` and `each.value` are both the hill.

</details>
<details class="hint"><summary>Hint 3 — the outputs</summary>

Index the dome map by key: `local_file.dome["olympus"].filename`. And `keys()` of the whole resource gives the names (sorted).

</details>
