# 🏗️ Project 6.7 — Dev & Prod Colonies

> *"Same ritual. Same runes. Two craters apart. The test colony may crack; the real one may not."*

Everything from Chapter 6 in one layout you will meet at work: one codebase, cast into a **dev** and a **prod** world, both reading a shared **orbital** stack through its state.

### The design decision: what goes where

There are two separate questions, and they get two separate answers:

1. **What differs between dev and prod?** (sizes, protections) → **`dev.tfvars` and `prod.tfvars`.** They are plain files: reviewed in pull requests, diffable (`diff dev.tfvars prod.tfvars` shows *exactly* how prod differs), and testable, because a test can pass the same values. The alternative, a map in the code keyed by `terraform.workspace`, hides the differences in logic and makes the tests depend on which workspace happens to be selected.
2. **Where does each world's memory live?** → **workspaces** `dev` and `prod`. Locally they're the simplest way to keep two states for one folder. At work you would often use partial backend configuration instead (`-backend-config=prod.s3.hcl`, quest 6.4), so prod's state sits in a different bucket with different permissions. The `.tfvars` part stays exactly the same either way.

Values that are the **same** in every world (the colony's name) stay as `default`s in `variables.tf`. And there is deliberately **no** `terraform.tfvars`: an auto-loaded file would leak into both worlds and into the tests.

The price of this layout: two things must match — the selected workspace and the `-var-file`. Cast `prod.tfvars` into the `dev` workspace and prod's settings overwrite dev's memory. The Oracle checks that this didn't happen. At work, a small script or `just` recipe that takes one argument (`dev`/`prod`) and passes both takes care of it.

## 📐 Specification

**`orbital/`** — complete. Outputs `station_name`, `relay_frequency_mhz` and `docking_ports` (a map: `dev` → `D-7`, `prod` → `P-1`). Cast it once; both worlds read it.

**`variables.tf`**

| Variable | Type | Default | Rule |
|---|---|---|---|
| `environment` | string | — required | `"dev"` or `"prod"` |
| `colony_name` | string | `"Ares Prime"` | |
| `domes` | number | — required | at least 1 |
| `oxygen_reserve_days` | number | — required | |
| `protected` | bool | `false` | |

**`main.tf`** (all files under `out/<environment>/`)

- `data "terraform_remote_state" "orbital"` — local backend, `orbital/terraform.tfstate`.
- `local.manifest` — an object with `environment`, `colony`, `domes`, `oxygen_reserve_days`, `protected`, `station`, `frequency_mhz`, `docking_port` (this environment's port).
- `local_file.dome` — `var.domes` files `dome-1.txt` … `dome-N.txt`, content `Dome <n> of <colony_name> (<environment>)` + newline.
- `local_file.manifest` — `manifest.json`, `jsonencode(local.manifest)`. Read-only (`"0444"`) when protected, else `"0644"`. Precondition: a protected world needs `oxygen_reserve_days >= 30`.
- `local_file.vault` — only when protected: `vault.json`, the manifest's content.

**`outputs.tf`** — `environment`, `manifest_path`, `dome_files` (list of filenames), `docking_port`.

**`dev.tfvars`** — `environment = "dev"`, 1 dome, 7 days of oxygen, not protected.
**`prod.tfvars`** — `environment = "prod"`, 3 domes, 90 days of oxygen, protected.

## 🎯 Your Quest

<div class="quest">

🏗️ **Project:** `quests/06_many_worlds/07_project_dev_prod_colonies`

1. `cd orbital && terraform init && terraform apply && cd ..`
2. Write the ritual and both `.tfvars` files until the Gatekeepers bow (`just quest` — the tests only scry, so they never touch your worlds).
3. Cast both worlds:

   ```bash
   terraform workspace new dev  && terraform apply -var-file=dev.tfvars
   terraform workspace new prod && terraform apply -var-file=prod.tfvars
   ```

4. `just quest` again: the Oracle visits both workspaces and checks each remembers its own environment, and that a plan with the matching `.tfvars` shows no changes.

Then look around: `ls -l out/*`, `terraform workspace select dev && terraform output -json | jq`, `diff dev.tfvars prod.tfvars`. Try the classic accident on purpose: `terraform workspace select dev && terraform plan -var-file=prod.tfvars` — read what it would do to dev. (`just play 7` casts `play.tfvars`, a dev world, into the selected workspace and shows both worlds.)

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — a count that is 0 or 1</summary>

```hcl
count = var.protected ? 1 : 0
```

Refer to it as `local_file.vault[0]` — and only where you know it exists.

</details>
<details class="hint"><summary>Hint 2 — this world's docking port</summary>

`data.terraform_remote_state.orbital.outputs.docking_ports[var.environment]`. The dome files: `"${local.dir}/dome-${count.index + 1}.txt"`. All dome filenames at once: `local_file.dome[*].filename`.

</details>
<details class="hint"><summary>Hint 3 — the protections</summary>

```hcl
file_permission = var.protected ? "0444" : "0644"

lifecycle {
  precondition {
    condition     = !var.protected || var.oxygen_reserve_days >= 30
    error_message = "…"
  }
}
```

</details>
