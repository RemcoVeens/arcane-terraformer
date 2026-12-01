# ⚔️ 5.6 — Where Sigils Come From

> *"Some sigils are carved in your own workshop. Some are kept in the Great Registry. Some are copied from another mage's grimoire — and a wise mage notes which page, of which edition."*

## ⚡ The Concept

The `source` argument decides where `terraform init` gets a module's code. Three kinds cover almost everything you'll see at work.

### 1. Local paths

```hcl
source = "./modules/relay"
source = "../shared/network"
```

Must start with `./` or `../`. Nothing is downloaded or copied: Terraform reads the folder in place, so edits take effect immediately (after the first `init`). A local module has **no version** — it is whatever is in the folder, versioned together with the code that calls it.

Without the `./`, Terraform reads `modules/relay` as a *remote* address and refuses.

### 2. The registry

```hcl
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"   # <NAMESPACE>/<NAME>/<PROVIDER>
  version = "~> 5.2"
}
```

The public registry (registry.terraform.io) — or a private one, then with a hostname in front: `app.terraform.io/my-org/vpc/aws`. Registry modules are the **only** kind that accept a `version` argument, with the same constraint syntax as providers (`~> 5.2` = at least 5.2, below 6.0). Put `version` on a local path and init stops with *"Invalid registry module source address"*.

### 3. Git

```hcl
source = "git::https://github.com/arcane-order/sigils.git//modules/habitat?ref=v2.1.0"
#         └─ protocol  └─ repository URL                 └─ subfolder     └─ tag, branch or commit
```

- `git::` forces git (`github.com/org/repo` without it is a shorthand that also works).
- `//subfolder` selects a module inside the repo — note the **double** slash.
- `?ref=` pins a tag, a branch or a commit SHA. **Always pin.** No `ref` means "whatever the default branch says today".
- Private repos: `git::ssh://git@github.com/org/repo.git?ref=v1.0.0` uses your SSH key.

There are more (`https://…zip` archives, S3, GCS), but these three are the daily bread.

### Updating, and what is *not* locked

`terraform init` downloads remote modules into `.terraform/modules/`. It does **not** re-download them on the next init. To move to a newer version that your `version` constraint allows, or to re-fetch a changed git ref: `terraform init -upgrade`.

And the big one: **`.terraform.lock.hcl` locks providers, never modules.** A registry module with `version = "~> 5.2"` may give a colleague 5.9 and you 5.3. If you need reproducibility, pin modules exactly (`version = "5.2.1"`, `?ref=<commit sha>`).

<div class="compare">

🦀 **Rust:** `Cargo.toml` → `relay = { path = "./relay" }`, `vpc = "5.2"` (crates.io), `sigils = { git = "https://…", tag = "v2.1.0" }`. Cargo.lock then pins *all* of them.
🔴 **Terraform:** `source = "./relay"`, `source = "ns/vpc/aws"` + `version = "~> 5.2"`, `source = "git::https://…?ref=v2.1.0"`. But the lock file pins only *providers* — pin modules yourself.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **`source` can't be a variable.** Modules are installed before anything is evaluated, so `source = var.x` is an error. Same for `version`.
- **One slash or two.** `repo.git/modules/habitat` is a different URL; `repo.git//modules/habitat` is a subfolder of the repo.
- **Unpinned `ref`.** Someone pushes to `main`, your next `init -upgrade` gets it, and the plan changes for reasons nobody in your repo wrote.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/05_sigils_of_the_order/06_sigil_origins`

`terraform init` refuses two module calls — fix them (the init errors tell you how). Then fill in `catalog.tf`: write the source address of a registry module, a version constraint, and a pinned git source with a subfolder. Nothing is fetched; the Gatekeepers check that you can write them.

</div>

## 📜 The Grimoire

<div class="grimoire">

- Local: `./path` or `../path` — no `version`
- Registry: `NAMESPACE/NAME/PROVIDER` (+ `HOST/` for private) + `version = "~> X.Y"`
- Git: `git::https://HOST/REPO.git//SUBDIR?ref=TAG`
- `terraform init -upgrade` — fetch newer allowed versions
- Lock file = providers only. Pin modules in the `version` / `ref` yourself.

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the init errors</summary>

The first error literally suggests the fix: a path relative to the current module starts with `./`. For the second: a local module can't have a `version` — delete that line.

</details>
<details class="hint"><summary>Hint 2 — the registry</summary>

Namespace, name, provider — in that order, separated by `/`. "5.2.0 or later, but below 6.0" is `~> 5.2` (not `~> 5.2.0`, which would stop below 5.3).

</details>
<details class="hint"><summary>Hint 3 — git</summary>

Start with `git::`, then the repository URL including `.git`, then `//` and the folder, then `?ref=` and the tag.

</details>
