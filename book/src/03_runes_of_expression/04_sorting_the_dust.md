# ⚔️ 3.4 — Sorting the Dust

> *"Every grain of dust is a record. Most mages drown in them. The Engine has a tool for every heap — if you know their names."*

## ⚡ The Concept

Terraform has no user-defined functions (well — not in plain HCL), but more than a hundred built-in ones. These are the collection tools you'll use weekly:

| Function | Does | Example → result |
|---|---|---|
| `length(c)` | number of elements (also string length) | `length(["a", "b"])` → `2` |
| `concat(l1, l2, …)` | join lists | `concat(["a"], ["b", "c"])` → `["a", "b", "c"]` |
| `distinct(l)` | drop duplicates, keep first occurrence & order | `distinct(["a", "b", "a"])` → `["a", "b"]` |
| `flatten(l)` | lists of lists → one flat list | `flatten([["a"], [], ["b"]])` → `["a", "b"]` |
| `merge(m1, m2, …)` | combine maps; **later wins** on equal keys | `merge({a = 1}, {a = 2, b = 3})` → `{a = 2, b = 3}` |
| `keys(m)` / `values(m)` | the keys (sorted) / values (in key order) | `keys({b = 1, a = 2})` → `["a", "b"]` |
| `lookup(m, k, default)` | `m[k]`, or `default` if the key is missing | `lookup({a = 1}, "z", 0)` → `0` |
| `contains(l, v)` | is `v` in the list? | `contains(["a"], "b")` → `false` |
| `zipmap(keys, values)` | two lists → one map | `zipmap(["a", "b"], [1, 2])` → `{a = 1, b = 2}` |
| `coalesce(a, b, …)` | the first argument that isn't `null` (or `""`) | `coalesce(null, "x")` → `"x"` |

### `try` and `can`: errors as values

Some expressions don't just give an empty answer — they **fail**: indexing a missing key, `[0]` of an empty list, `tonumber("abc")`.

```hcl
try(local.last_report.olympus, "unknown")   # the first argument that evaluates without error
can(local.sensors.olympus[0])               # true if it evaluates without error, else false
```

`try` is perfect for optional, deeply nested data (decoded JSON, Quest 3.8). `can` is mostly used in variable validation (`can(regex(…))`, Chapter 4).

<div class="compare">

🦀 **Rust:** `a.iter().chain(b)`, `dedup`, `flatten()`, `HashMap::extend`, `map.get(k).unwrap_or(&d)`, `opt.or(other)`, `result.unwrap_or(…)` / `.is_ok()`.
🔴 **Terraform:** `concat`, `distinct`, `flatten`, `merge`, `lookup(m, k, d)`, `coalesce`, `try` / `can` — same toolbox, no method syntax: everything is `function(value, …)`.

</div>

### Maps are always sorted

A map has no insertion order: `keys()`, `values()`, `for` and `jsonencode` all walk it in **lexical key order**. `{ jezero = …, gale = … }` comes out as `gale`, `jezero`.

## ⚠️ Pitfalls

<div class="pitfall">

- **`merge` is shallow.** Nested maps are replaced as a whole, not merged recursively.
- **`try` hides *all* errors**, typos included: `try(local.last_reprot.gale, "x")` happily returns `"x"`. Keep the expression inside `try` small.
- **`coalesce` skips `""` too**, and needs all arguments to share a type. For "null or a value" it's perfect; for empty strings be deliberate.
- **`lookup` without a default** is just `m[k]` — it fails on a missing key. Its whole point is the third argument.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/03_runes_of_expression/04_sorting_the_dust`

Twelve locals, one or two functions each. Run `terraform console` in the quest folder and try each expression before you write it down — `local.all_gases`, then `distinct(local.all_gases)`, …

</div>

## 📜 The Grimoire

<div class="grimoire">

- `length` `concat` `distinct` `flatten` `merge` `keys` `values` `zipmap`
- `lookup(m, k, default)` · `contains(list, v)` · `coalesce(a, b)`
- `try(expr, fallback)` · `can(expr)` → bool
- maps iterate in key order

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — which function?</summary>

1 concat · 2 distinct · 3 length · 4 keys · 5 values + flatten · 6 merge · 7 lookup · 8 contains · 9 zipmap · 10 coalesce · 11 try · 12 can

</details>
<details class="hint"><summary>Hint 2 — the tricky ones</summary>

`all_sensors = flatten(values(local.sensors_by_station))`. For `merge`, the map whose values should *win* goes last. `lookup(local.calibration, "xe", 1)`.

</details>
<details class="hint"><summary>Hint 3 — try & can</summary>

Put the failing expression itself inside: `try(local.last_report.olympus, "...")` and `can(local.sensors_by_station.olympus[0])`.

</details>
