# ⚔️ 6.4 — Two Memories

> *"One ritual, two colonies. If they ever shared a memory, unmaking the test dome would unmake the real one."*

## ⚡ The Concept

### Partial backend configuration

A backend block can't contain variables. So how do you point the same code at a dev state and a prod state? You leave the block (partly) empty, and fill it in at `init` time:

```hcl
terraform {
  backend "local" {}            # the settings come from -backend-config
}
```

```hcl
# dev.backend.hcl — only assignments, like a .tfvars file
path = "memories/dev.tfstate"
```

```bash
terraform init -backend-config=dev.backend.hcl
terraform init -backend-config="path=memories/dev.tfstate"     # or key=value, repeatable
```

`init` merges the block and the extra settings and remembers the result in `.terraform/`. Later plain `terraform init` runs (like the quest runner's) keep using it.

At work this is how one codebase gets one state per environment, and how credentials stay out of the code:

```hcl
# prod.s3.hcl
bucket = "acme-terraform-state-prod"
key    = "colonies/terraform.tfstate"
region = "eu-west-1"
```

```bash
terraform init -backend-config=prod.s3.hcl
```

### Switching: `-reconfigure`, not `-migrate-state`

When you switch from the dev memory to the prod memory, you do **not** want to carry dev's state along:

```bash
terraform init -reconfigure -backend-config=prod.backend.hcl
```

`-reconfigure` means "use this backend, and forget about the old one". `-migrate-state` would *copy* dev's memory into prod's: prod would then believe it owns dev's resources. That's how real outages happen.

<div class="compare">

🦀 **Rust:** the same binary, pointed at a different database by `DATABASE_URL`. The code doesn't change; what it talks to does.
🔴 **Terraform:** the same ritual, pointed at a different memory by `-backend-config`. Same code, separate state.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **"Backend configuration changed"** when you add `-backend-config` after an earlier `init` without it: Terraform asks whether to migrate or reconfigure. With no state to move, `-reconfigure` is right.
- **Which memory am I on?** Nothing on the screen tells you. Look at `.terraform/terraform.tfstate` (`jq .backend.config`), or wrap the commands in a script or `just` recipe that always passes the backend file *and* the matching `.tfvars` together.
- **`-migrate-state` between environments** copies dev's resources into prod's memory. Only migrate when you *move* one environment, never when you *switch* between two.
- **Lost `.terraform/`** (fresh clone, CI): plain `init` then uses an empty config. Always pass `-backend-config` in pipelines.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/06_many_worlds/04_two_memories`

Make the backend block empty, write `dev.backend.hcl` and `prod.backend.hcl`, and cast the ritual into **both** memories (`-var world=dev` in the dev one, `-var world=prod` in the prod one). The Oracle reads both state files: each must hold its own governor.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `backend "local" {}` + `init -backend-config=FILE` or `-backend-config="k=v"`
- switch environment: `init -reconfigure -backend-config=…`
- move one environment: `init -migrate-state`
- current settings: `jq .backend.config .terraform/terraform.tfstate`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the backend files</summary>

Each is a single line, like a `.tfvars` file: `path = "memories/dev.tfstate"`. They live next to `main.tf`.

</details>
<details class="hint"><summary>Hint 2 — the order of the spells</summary>

`init` with the dev file → `apply -var world=dev` → `init -reconfigure` with the prod file → `apply -var world=prod`. If an `init` complains that the backend changed and you have no state yet, add `-reconfigure`.

</details>
