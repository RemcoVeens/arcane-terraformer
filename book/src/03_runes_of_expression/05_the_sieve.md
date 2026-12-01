# ⚔️ 3.5 — The Sieve

> *"Pour the readings through the sieve. Some fall through, some stay behind, and what stays behind takes the shape of the mesh."*

## ⚡ The Concept

### `for` expressions

A `for` expression builds a new collection from an old one. The brackets decide the result:

```hcl
[for r in var.readings : r.value]                      # → a list (tuple)
{for r in var.readings : r.station => r.value}         # → a map (object)
```

Over a map you get key and value; over a list you can get index and value:

```hcl
{for gas, vals in local.by_gas : gas => length(vals)}
[for i, r in var.readings : "${i}: ${r.gas}"]
```

### Filtering with `if`

```hcl
[for r in var.readings : r.value if r.gas == "co2"]
```

Elements for which the condition is false are left out.

### Grouping with `...`

In the map form every key must be unique — two readings with gas `co2` are an error: *"Duplicate object key"*. Add `...` after the value and the Engine **groups** instead: every key gets the *list* of all its values.

```hcl
{for r in var.readings : r.gas => r.value...}
# → { ch4 = [12], co2 = [953, 961, 940], o2 = [1300, 1500] }
```

### Splat: `[*]`

Plucking one attribute from every element is so common it has a shorthand:

```hcl
var.readings[*].station        # same as [for r in var.readings : r.station]
```

Bonus trick: `[*]` on a single value that may be `null` gives `[]` or a one-element list — handy later for optional blocks.

<div class="compare">

🦀 **Rust:** `readings.iter().filter(|r| r.gas == "co2").map(|r| r.value).collect::<Vec<_>>()` and `.into_group_map()` from itertools.
🔴 **Terraform:** `[for r in var.readings : r.value if r.gas == "co2"]` and `{for r in var.readings : r.gas => r.value...}` — map, filter and group in one bracket.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Order of the parts:** `[for x in xs : <value> if <cond>]`. The `if` comes last, the `...` comes right after the value.
- **Map results are sorted by key**, whatever order the input had.
- **Keys must be strings.** `{for r in … : r.value => r.gas}` with number keys converts them to strings.
- **Splat only plucks.** For anything more (filter, combine, rename), write a `for`.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/03_runes_of_expression/05_the_sieve`

Fix the broken grouping (the Engine's error message tells you how), then fill in five more locals: a splat, a mapping, a filter, a map, and a `for` over a map. A second Gatekeeper run feeds the sieve other readings.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `[for x in xs : f(x)]` · `[for i, x in xs : …]` · `[for k, v in m : …]`
- `{for x in xs : key(x) => value(x)}` · `… => value(x)...` groups
- `[for x in xs : x if cond(x)]`
- `xs[*].attr`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — by_gas</summary>

Three dots, right after `r.value`.

</details>
<details class="hint"><summary>Hint 2 — the lists</summary>

`stations = var.readings[*].station`. The labels are `"${r.station}/${r.gas}"` for each `r`. `co2_values` is a list of `r.value` with an `if`.

</details>
<details class="hint"><summary>Hint 3 — the maps</summary>

`by_key` is like `labels`, but with `{ … => r.value }`. `readings_per_gas` iterates `local.by_gas` with two variables: `for gas, values in local.by_gas : gas => …`.

</details>
