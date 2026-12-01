# 🏗️ Project 4.9 — The Dome District

> *"Write the district once. Then let the council argue about domes all they like: a line in a map, and the sigil does the rest."*

This project uses everything from Chapter 4: a whole district raised from **one map**, guarded at the gate, with an optional shield generator, a guarantee that everyone has a home, and an omen when it gets crowded. Two small spells you may need:

- `sum(list)` adds up a list of numbers: `sum([for d in var.domes : d.capacity])`.
- `join(", ", list)` glues strings together; `sort(list)` sorts them.

## 📐 Specification

**`variables.tf`** — each variable with a description, a precise type, and its wards:

| Variable | Type | Default | Wards |
|---|---|---|---|
| `district` | string | — | 3–30 chars: lowercase letters, digits, dashes; starts with a letter |
| `domes` | map of objects: `biome` (string), `capacity` (number), `shielded` (optional bool, default `false`) | — | at least one dome · every biome is `alpine`, `desert`, `forest` or `wetland` · every capacity a whole number 1–500 (three `validation` blocks) |
| `population` | number | — | a whole number ≥ 0 |
| `storm_season` | bool | `false` | `null` means `false` (`nullable = false`) |

**`main.tf`**

- A `terraform` block: Terraform `>= 1.7`, `local ~> 2.5`, `random ~> 3.6`.
- `locals`: `total_capacity` (sum of the capacities), `shielded` (sorted list of the names of shielded domes).
- `random_pet.keeper`: one per dome (`for_each`), two words.
- `local_file.dome`: one per **keeper** (chain the `for_each`) → `out/domes/<name>.txt`:
  `<name>: <biome> dome for <capacity> souls, kept by <keeper>.` plus a newline.
- `local_file.shield_generator`: exists only when it is storm season **and** at least one dome is shielded → `out/shield-generator.txt`:
  `Shielding: <shielded names, sorted, joined with ", ">` plus a newline.
- `local_file.district_map` → `out/district.json`, the `jsonencode()` of:
  `district`, `population`, `total_capacity`, `domes` (a map: name → `{ biome, capacity, shielded, keeper }`), and `shield_generator` (its filename, or `null`).
  With a **postcondition**: the `total_capacity` in its own content (`self`) is at least the population.
- A `check` block `elbow_room`: the population is at most 90% of the total capacity.

**`outputs.tf`** — `total_capacity`, `keepers` (dome name → keeper name), `district_map` (the map's filename), `shield_generator` (its filename, or `null`).

## 🎯 Your Quest

<div class="quest">

🏗️ **Project:** `quests/04_multiplying_sigil/09_project_dome_district`

Build the district. When the Gatekeepers bow, raise it for real:

```bash
just play 4      # terraform apply with play.tfvars, then shows the domes and the district map
just unplay 4    # unmake it again
```

Then play with `play.tfvars` and read every plan before you say yes:

- remove `hellas` (in the *middle* of the map) — only that dome and its keeper are unmade, and the district map is rewritten;
- set `storm_season = false` — the generator is unmade, the map changes;
- set `population = 330` — an omen (a warning), but the district stands;
- set `population = 400` — the oath breaks;
- set a biome to `"lava"` — refused at the gate, before anything is planned.

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — validating every dome</summary>

A condition about a whole map is `alltrue()` over a `for` expression:

```hcl
condition = alltrue([for d in var.domes : contains(["alpine", …], d.biome)])
```

</details>
<details class="hint"><summary>Hint 2 — the shield generator's count</summary>

Two conditions joined with `&&` inside the conditional: `var.storm_season && length(local.shielded) > 0 ? 1 : 0`. Its filename in the map and the output: `one(local_file.shield_generator[*].filename)`.

</details>
<details class="hint"><summary>Hint 3 — the domes in the map</summary>

A `for` expression over `var.domes` that builds an object per dome, looking up the keeper by name:

```hcl
domes = {
  for name, d in var.domes : name => {
    biome  = d.biome
    # …
    keeper = random_pet.keeper[name].id
  }
}
```

</details>
<details class="hint"><summary>Hint 4 — the postcondition</summary>

`self.content` is the JSON text. `jsondecode(self.content).total_capacity >= var.population`.

</details>
