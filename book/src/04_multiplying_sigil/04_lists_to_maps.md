# ⚔️ 4.4 — From Lists to Maps

> *"Rosters come as lists. Sigils want maps. Between them stands one line of glyphs, and every Terraformer writes it a hundred times."*

## ⚡ The Concept

Most real input is a **list of objects**: users from a CSV, services from a YAML file, rules from a JSON API.

```hcl
crew = [
  { name = "ilya", role = "commander", dome = "olympus" },
  { name = "noor", role = "botanist",  dome = "tharsis" },
]
```

`for_each` refuses it (a list, and not of strings either). `toset()` doesn't help: a set of *objects* is still not a set of strings. What you want is a map keyed by something **unique and stable**. A `for` expression builds it:

```hcl
locals {
  crew_by_name = { for c in var.crew : c.name => c }
}

resource "local_file" "quarters" {
  for_each = local.crew_by_name
  # each.key   = "ilya"
  # each.value = { name = "ilya", role = "commander", dome = "olympus" }
}
```

`{ for x in list : KEY => VALUE }` — curly braces make a map, square brackets `[for x in list : VALUE]` a list. Add `if` to filter: `{ for c in var.crew : c.name => c if c.role != "ghost" }`.

### Grouping with `...`

Map keys must be unique: two crew members in the same dome would collide, and Terraform says so. If you *want* to collect them, add `...` after the value. It groups the values per key into a list:

```hcl
{ for c in var.crew : c.dome => c.name... }
# → { olympus = ["ilya", "tomas"], tharsis = ["noor"] }
```

<div class="compare">

🦀 **Rust:** `crew.into_iter().map(|c| (c.name.clone(), c)).collect::<HashMap<_, _>>()` — and grouping is the `entry(k).or_default().push(v)` dance.
🔴 **Terraform:** `{ for c in var.crew : c.name => c }` and `{ for c in var.crew : c.dome => c.name... }`. One line each.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Pick a stable key.** The key is the instance's identity forever. Key by `name`, `id`, `email` — never by list index (`for i, c in var.crew : i => c` brings the shifting count back).
- **Duplicate keys** are an error (*"Duplicate object key"*), not silently merged. Either the key isn't unique, or you meant `...`.
- **`toset(var.crew)`** doesn't work: `for_each` wants a set of *strings*.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/04_multiplying_sigil/04_lists_to_maps`

`terraform validate` refuses `for_each = var.crew`. Build `local.crew_by_name`, feed it to `for_each`, and output who sleeps in which dome. The Gatekeepers then remove the *first* crew member: keyed by name, nobody else's quarters change.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `[for x in list : expr]` → list · `{ for x in list : k => v }` → map
- `{ for k, v in map : k => v if cond }` — filter
- `{ for x in list : x.group => x.name... }` — group into lists
- `for_each = { for x in var.list : x.id => x }` — the one-liner you'll write a hundred times

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the local</summary>

A `for` expression in curly braces, with the crew member's name as the key and the whole object as the value.

</details>
<details class="hint"><summary>Hint 2 — the output</summary>

Key: `c.dome`. Value: `c.name`. Two crew members share olympus, so end the value with `...`.

</details>
