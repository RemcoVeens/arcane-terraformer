# 🏗️ Project 1.9 — The Landing Beacon

> *"Somewhere beyond the asteroid belt, the Order is listening for one signal: who landed, where, and with what. Build the beacon that sends it."*

This project uses everything from Chapter 1. No new concepts, except one small spell:

### `jsonencode()`

Terraform has built-in **functions** (Chapter 3 has many). `jsonencode(value)` turns any HCL value into a JSON string:

```hcl
content = jsonencode({
  colony = var.colony.name
  crew   = var.crew
})
# → {"colony":"Ares Prime","crew":[{"name":"Ilya","role":"commander"}, …]}
```

And `length(x)` gives the number of elements in a list, set or map.

## 📐 Specification

**`variables.tf`** — three inputs, each with a description and a precise type:

| Variable | Type | Default |
|---|---|---|
| `colony` | object: `name` (string), `site` (object: `name` string, `latitude` number, `longitude` number, `elevation` optional number defaulting to `-2600`) | — required |
| `crew` | list of objects with `name` and `role` (both strings) | — required |
| `supplies` | map of numbers | `{}` |

**`main.tf`**

- A `terraform` block: Terraform `>= 1.7`, `local ~> 2.5`, `random ~> 3.6`.
- `random_pet.callsign`: two words.
- `local_file.manifest` → `out/manifest.json`: the JSON encoding of an object with `colony` (name), `site` (the whole site object), `callsign`, `crew`, `supplies`.
- `local_file.beacon` → `out/beacon.txt`, exactly one line:
  `📡 <colony name> calling the Order. Callsign <callsign>. <crew count> souls landed at <site name>.` followed by a newline.

**`outputs.tf`** — `callsign`, `beacon` (the beacon file's content), `manifest_path` (the manifest's filename).

## 🎯 Your Quest

<div class="quest">

🏗️ **Project:** `quests/01_landfall/09_project_landing_beacon`

Build the beacon. When the Gatekeepers bow, light it for real:

```bash
just play 1      # terraform apply with play.tfvars, then shows the beacon and manifest
just unplay 1    # destroy it again
```

Edit `play.tfvars` — it's your colony. Change a crew member and `just play 1` again: watch the plan show `~` or `-/+` for the files.

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the colony type</summary>

Objects nest:

```hcl
type = object({
  name = string
  site = object({
    name = string
    # …
  })
})
```

</details>
<details class="hint"><summary>Hint 2 — the crew type</summary>

`list(object({ name = string, role = string }))` — `terraform fmt` will spread it over multiple lines for you.

</details>
<details class="hint"><summary>Hint 3 — the beacon line</summary>

One string with four interpolations: `var.colony.name`, `random_pet.callsign.id`, `length(var.crew)`, `var.colony.site.name`. Don't forget the `\n`.

</details>
