# ⚔️ 6.3 — Where Memory Lives

> *"A memory kept in one mage's pocket dies with the mage. The Order keeps its memories in the archive, under lock, where every mage can read them — but only one may write at a time."*

## ⚡ The Concept

### Backends

The **backend** decides where the state is stored. Without a `backend` block you get the **local** backend with its defaults: `./terraform.tfstate`. You can declare it explicitly, with another path:

```hcl
terraform {
  backend "local" {
    path = "memory/colony.tfstate"
  }
}
```

A backend block is special:

- **No variables, locals or functions** in it — not even `path.module`. The backend is set up during `init`, before anything else in the ritual is evaluated. Only literal values (or partial configuration, next quest).
- At most **one** backend per root module.
- Changing it requires `terraform init` again. `init` remembers the backend's configuration in `.terraform/terraform.tfstate` — a confusing name: that file holds no resources, only "which backend, with which settings".

### Moving the memory

When the backend changes and there is already state, `init` must decide what to do with the old memory:

| Command | What happens |
|---|---|
| `terraform init -migrate-state` | copy the existing state into the new backend (asks for confirmation; `-force-copy` answers yes) |
| `terraform init -reconfigure` | use the new backend, **ignore** the old state completely |

Plain `terraform init` refuses to guess and tells you to pick one. With `-input=false` (as in CI, or in the quest runner) it can't ask, so it stops with an error.

### Remote backends (at work)

On a team the state never lives on a laptop. It lives in a **remote backend** that everybody's Engine reads and writes:

```hcl
terraform {
  backend "s3" {
    bucket       = "acme-terraform-state"
    key          = "colonies/prod/terraform.tfstate"
    region       = "eu-west-1"
    encrypt      = true
    use_lockfile = true          # S3-native locking (Terraform 1.10+); older setups use dynamodb_table
  }
}
```

Its cousins: `azurerm` (a blob in a storage account: `resource_group_name`, `storage_account_name`, `container_name`, `key`), `gcs` (`bucket`, `prefix`), and HCP Terraform (a `cloud { organization = … workspaces { … } }` block instead of `backend`).

**Locking**: while one `apply` runs, the backend holds a lock, so a second `apply` waits or fails with *"Error acquiring the state lock"*. Two people casting at the same time would otherwise each write their own version of the truth, and one of them would be lost. If a crashed run leaves a stale lock: `terraform force-unlock LOCK_ID` — only once you're sure nobody is still running. The local backend locks too, but only on your own machine.

**State is secret.** It contains every attribute of every resource, including generated passwords. Encrypt the bucket, restrict who can read it, and never commit `terraform.tfstate`.

<div class="compare">

🦀 **Rust:** `CARGO_TARGET_DIR` moves where builds go. Move it carelessly and the worst case is a slow rebuild.
🔴 **Terraform:** the backend moves where *memory* goes. Move it carelessly and the Engine forgets what it built — and plans to build it all again, next to the originals. Always `-migrate-state`.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Changing the backend without migrating** = an empty memory. The next plan wants to create everything again. The old state is still where it was; `-migrate-state` brings it over.
- **`path.module` in a backend** is not allowed. A relative `path` is relative to the folder where you run `terraform`.
- **`.terraform/terraform.tfstate` is not your state.** Deleting `.terraform/` only forgets the backend settings and providers; `init` brings them back.
- **After migration** the old `terraform.tfstate` stays behind, emptied, next to a `terraform.tfstate.backup`. Don't copy them back by hand.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/06_many_worlds/03_where_memory_lives`

Cast the ritual with the default backend, then declare a local backend with `path = "memory/colony.tfstate"` and **move** the memory there. Run `just quest` right after adding the block, before migrating, and read the init gate's complaint. The Oracle checks the configured backend, that the founder lives in the new memory and no longer in the old one, and that the plan is clean: the same founder, not a new one.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `terraform { backend "local" { path = "…" } }` — literals only
- `init -migrate-state` (copy) · `init -reconfigure` (ignore old) · `-force-copy` (yes)
- remote: `s3` (+ `use_lockfile`), `azurerm`, `gcs`, `cloud { }` (HCP)
- `terraform force-unlock ID` · `-lock-timeout=60s`
- `.terraform/terraform.tfstate` = backend settings, not resources

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — "Can't ask approval for state migration"</summary>

That's the runner's `terraform init -input=false` meeting your old state. Run `terraform init -migrate-state` yourself, in the quest folder, and answer `yes`.

</details>
<details class="hint"><summary>Hint 2 — the block</summary>

It goes *inside* the existing `terraform { }` block, next to `required_version`:

```hcl
  backend "local" {
    path = "…"
  }
```

</details>
<details class="hint"><summary>Hint 3 — "the memory holds no founder"</summary>

You configured the backend before you ever applied, so there was nothing to migrate. That's fine: `terraform apply` now writes straight into `memory/colony.tfstate`.

</details>
