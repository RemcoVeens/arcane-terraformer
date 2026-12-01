# 🏗️ Project 5.8 — Three Settlements

> *"Olympus on the mountain's flank, Jezero by the old lake bed, Gale in the crater's shadow. Three settlements, one sigil — and a single census the Order can read from across the void."*

This project uses everything from Chapter 5: carve a reusable **settlement** sigil, then invoke it once per settlement with `for_each` and combine the results at the root. No new concepts — but this time you write both sides of the API.

## 📐 Specification

### The sigil: `modules/settlement/`

**`variables.tf`** — each with a description:

| Variable | Type | Default |
|---|---|---|
| `key` | string — short lowercase id, e.g. `"olympus"` | — required |
| `population` | number | — required |
| `domes` | number | `2` |
| `out_dir` | string | — required |

**`main.tf`**

- A `terraform` block: Terraform `>= 1.7`, `local ~> 2.5`, `random ~> 3.6`. **No `provider` blocks.**
- `random_pet.name`: `prefix` = the key, `length = 2` → `olympus-brave-otter`.
- `local_file.habitat`: one per dome (`count`), at `<out_dir>/<key>/habitat-<N>.txt` with N starting at **1**, content `🏠 Habitat <N> of <name>` and a newline.
- `local_file.census`: at `<out_dir>/<key>/census.json`, content the `jsonencode` of an object with exactly `settlement` (the key), `name`, `population`, `domes`.

**`outputs.tf`** — each with a description:

| Output | Value |
|---|---|
| `name` | the settlement's name |
| `census` | an object: `name`, `population`, `domes`, `habitats` (list of the habitat filenames), `census_path` (the census file's filename) |

### The root

- `variables.tf` is given: `settlements`, a map of `{ population, domes = optional(number, 2) }`.
- `main.tf`: `module "settlement"` with `for_each = var.settlements`, `out_dir = "${path.module}/out"`.
- `outputs.tf`:
  - `census` — a map from settlement key to that settlement's `census` output.
  - `total_population` — the sum of all populations.

## 🎯 Your Quest

<div class="quest">

🏗️ **Project:** `quests/05_sigils_of_the_order/08_project_three_settlements`

Carve the sigil, then found the settlements. The Gatekeepers call your root with three settlements *and* test the sigil on its own. When they bow, found them for real:

```bash
just play 5      # terraform apply with play.tfvars, then shows the census
just unplay 5    # unmake them again
```

Then experiment: add a fourth settlement to `play.tfvars`, or give Gale another dome, and `just play 5` again. Watch the plan touch *only* the instance you changed — and run `terraform state list` to see every resource under `module.settlement["<key>"]`.

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the habitat files</summary>

With `count = var.domes`, `count.index` runs from 0. The file number is `count.index + 1` — use it in both the filename and the content. A path inside a subfolder is fine: `local_file` creates missing folders.

</details>
<details class="hint"><summary>Hint 2 — the census output</summary>

`local_file.habitat` is a list of instances, so `local_file.habitat[*].filename` is the list of filenames. The census output is an object literal:

```hcl
value = {
  name        = random_pet.name.id
  habitats    = local_file.habitat[*].filename
  # …
}
```

</details>
<details class="hint"><summary>Hint 3 — combining at the root</summary>

`module.settlement` is a map of instances: `{ for key, s in module.settlement : key => s.census }`. For the total, sum a list built with another `for` over the instances (or over `var.settlements`).

</details>
