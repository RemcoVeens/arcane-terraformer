# 🏗️ Project 2.9 — The Habitat Registry

> *"Three habitats, three copy-pasted blocks, and a fourth on its way. The registry must grow up — without a single colonist noticing."*

The colony's habitat registry is live. It was written in a hurry: one block per habitat, cryptic names. Your job is the refactor every Terraform codebase eventually needs: rewrite it cleanly **while it is running**, with **zero destroys**.

This project uses everything from Chapter 2: `for_each` addresses and `moved` blocks (2.6), `removed` (2.7), `replace_triggered_by` with `terraform_data` (2.1, 2.3). Two new small spells:

- `{ for key, pet in random_pet.name : key => pet.id }` builds a map from a `for_each` resource (Chapter 3 explains `for` expressions).
- `length(local_file.habitat)` counts the instances of a `for_each` resource.

## 📐 Specification

**What is live** is `legacy/main.tf` (and, as a starting point, a copy of it in `main.tf`): `random_pet.alpha_name`/`beta_name`/`gamma_name`, `local_file.alpha`/`beta`/`gamma` writing `out/habitats/<key>.json`, and `random_password.key`.

**`variables.tf`** (given): `habitats`, a map of `{ biome, capacity }` with default alpha, beta and the new **delta**, and `key_epoch` (number, default 1).

**`main.tf`**, version 2:

| Resource | Spec |
|---|---|
| `random_pet.name` | `for_each = var.habitats`, length 2 |
| `local_file.habitat` | `for_each = var.habitats`, file `out/habitats/<key>.json`, content `jsonencode({ name, biome, capacity })`, exactly as today |
| `terraform_data.key_epoch` | `input = var.key_epoch` |
| `random_password.registry_key` | was `random_password.key`; same arguments; **replaced whenever `key_epoch` changes** |

- **gamma is decommissioned**: it's no longer in `var.habitats`. The registry must *forget* its name and file; the file stays on disk as an archive.
- Against the live state the plan must contain **no destroy, no update, no replacement**: only moves, the two forgets, and the creation of `delta` (name and file) and `terraform_data.key_epoch`.

**`outputs.tf`**: `registry` (map key → name), `habitat_count` (number of habitat files), `key_fingerprint` (first 8 characters of the key's sha256, made non-sensitive; the TODO gives the expression).

## 🎯 Your Quest

<div class="quest">

🏗️ **Project:** `quests/02_memory_of_the_planet/09_project_habitat_registry`

Refactor the registry. The Gatekeepers test v2 on an empty planet (habitats come and go, the key rotates); the Oracle casts `legacy/` into a scratch planet and scries your registry against it: every DESTROY, UPDATE or REPLACE it lists is a colonist waking up in the cold.

When it passes, cast it for real:

```bash
just play 2      # apply with play.tfvars, then list the registry
just unplay 2    # destroy it again
```

Then bump the epoch, `terraform apply -var key_epoch=2 -var-file=play.tfvars`, and read the plan: one replacement, triggered by `terraform_data.key_epoch`.

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — order of work</summary>

Write the v2 resources first and delete the v1 blocks. Run `just quest`: the Gatekeepers should pass, and the Oracle will list every DESTROY and CREATE. Then add `moved` and `removed` blocks until only delta and the epoch are created.

</details>
<details class="hint"><summary>Hint 2 — the key</summary>

Not `keepers`: adding keepers to the live key changes its arguments and replaces it right now (the Oracle will show `REPLACE random_password.registry_key`). A `lifecycle { replace_triggered_by = [terraform_data.key_epoch] }` doesn't fire when the epoch is first created, only when it later changes.

</details>
<details class="hint"><summary>Hint 3 — the moves and forgets</summary>

Five `moved` blocks: two pets, two files, the key. Two `removed` blocks with `lifecycle { destroy = false }`: gamma's pet and gamma's file.

</details>
