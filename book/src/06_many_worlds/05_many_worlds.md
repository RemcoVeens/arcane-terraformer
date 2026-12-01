# ⚔️ 6.5 — Many Worlds

> *"The archive has many shelves. Each world's memory sits on its own shelf, and the ritual can always ask the librarian: which shelf am I reading from?"*

## ⚡ The Concept

### Workspaces

A **workspace** is a named state inside one backend. Every folder starts with one called `default`. Make more, and switch between them:

```bash
terraform workspace new dev          # create and select
terraform workspace new prod
terraform workspace list             # * marks the selected one
terraform workspace show             # → prod
terraform workspace select dev
terraform workspace delete dev       # only when its state is empty (or -force)
```

Same code, same backend, separate memories. Apply in `dev` and the `prod` state doesn't change.

### Where they live

With the local backend, `default` stays in `./terraform.tfstate` and every other workspace gets `terraform.tfstate.d/<name>/terraform.tfstate`. Remote backends use a prefix: S3 stores workspace `dev` at `env:/dev/<key>` (configurable with `workspace_key_prefix`). The selected workspace is remembered in `.terraform/environment`.

For one command you can pick a workspace without switching:

```bash
TF_WORKSPACE=prod terraform output -json
```

### `terraform.workspace`

The ritual can ask which world it's in:

```hcl
locals {
  world = terraform.workspace
  domes = lookup({ prod = 5 }, local.world, 1)       # prod: 5, anything else: 1
}

resource "local_file" "colony" {
  filename = "${path.module}/out/${local.world}/colony.txt"
  …
}
```

Workspaces separate *state*, not the *world*. Two workspaces that create the same file name, the same S3 bucket name or the same DNS record will fight over it. Put the workspace name into every name that must be unique.

### When to use them, and when not

Workspaces are great for **short-lived copies** of the same thing: a test environment per feature branch, a sandbox per developer. For **dev vs prod** many teams prefer separate backend configurations (previous quest) or separate folders, because every workspace shares the same backend and the same credentials: whoever can touch dev's state can touch prod's. HashiCorp's own docs say workspaces are not a strong isolation boundary. You'll weigh this in the project.

(HCP Terraform also has "workspaces" — there it means a whole separate stack with its own state, variables and permissions. Same word, different thing.)

<div class="compare">

🦀 **Rust:** `cfg!(debug_assertions)` lets the same source code ask how it was built, and behave a little differently.
🔴 **Terraform:** `terraform.workspace` lets the same ritual ask which world it is cast in. Keep the differences small and explicit — a ritual that is completely different per workspace is two rituals.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Nothing on screen tells you the workspace.** `terraform apply` in the wrong one is the classic accident. Run `terraform workspace show` first, or put it in your shell prompt.
- **Name collisions.** Separate state, shared reality: include `terraform.workspace` in names.
- **`terraform test` can't select a workspace.** It runs in whichever is selected, and `terraform.workspace` returns that name — so a test can pass in `dev` and fail in `prod`. Write tests that don't depend on it, or relative to it, like this quest's.
- **Deleting a workspace** with resources in it orphans them. Destroy first.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/06_many_worlds/05_many_worlds`

Make the ritual workspace-aware (three TODOs), then create the `dev` and `prod` workspaces and cast the ritual in each. Peek into `terraform.tfstate.d/`. The Gatekeepers scry in whichever workspace you have selected; the Oracle visits both worlds with `TF_WORKSPACE` and checks they remember 1 and 5 domes, each in its own file.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `terraform workspace new|select|list|show|delete NAME`
- `terraform.workspace` in the ritual
- local: `terraform.tfstate.d/NAME/terraform.tfstate` · S3: `env:/NAME/KEY`
- `TF_WORKSPACE=NAME terraform …` — one command, no switch
- `lookup(map, key, fallback)`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the locals</summary>

`terraform.workspace` is an expression like `path.module`: no quotes. `lookup(local.dome_counts, local.world, 1)` gives 1 for any world not in the map.

</details>
<details class="hint"><summary>Hint 2 — the commands</summary>

```bash
terraform workspace new dev && terraform apply
terraform workspace new prod && terraform apply
```

`new` already selects the new workspace.

</details>
