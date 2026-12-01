# ⚔️ 1.2 — Summoning the Familiars

> *"The Engine itself can do nothing but read and remember. The work is done by its familiars: one for files, one for chance, one for every cloud and every world."*

## ⚡ The Concept

### Providers

Terraform's core knows nothing about AWS, Docker or files. All of that comes from **providers**: plugins that teach the Engine about one platform. Each provider offers **resource types** (things it can create) and **data sources** (things it can look up).

| Provider | Gives you | Example resource type |
|---|---|---|
| `hashicorp/local` | files on this machine | `local_file` |
| `hashicorp/random` | random names, numbers, passwords | `random_pet` |
| `hashicorp/aws` | everything AWS | `aws_s3_bucket` |
| `kreuzwerker/docker` | Docker images & containers | `docker_container` |

The resource type's prefix (`local_`, `random_`) tells Terraform which provider it belongs to.

### Declaring them

```hcl
terraform {
  required_version = ">= 1.7"           # which Terraform CLI may run this

  required_providers {
    random = {
      source  = "hashicorp/random"      # <namespace>/<name> on registry.terraform.io
      version = "~> 3.6"                # >= 3.6, < 4.0
    }
  }
}
```

Without this block Terraform *guesses* `hashicorp/<name>` and takes the newest version. That works today and breaks the day a new major version ships, or for any provider not published by HashiCorp. Always declare them.

### Version constraints

| Constraint | Means |
|---|---|
| `= 3.6.2` | exactly that |
| `>= 3.6` | 3.6 or newer, including 4.x, 5.x… |
| `~> 3.6` | `>= 3.6, < 4.0` — "pessimistic": minor updates OK |
| `~> 3.6.2` | `>= 3.6.2, < 3.7` — only patch updates |

### `terraform init` and the lock file

`terraform init` downloads the providers into `.terraform/` and writes `.terraform.lock.hcl`: the **exact** version it picked, its checksums, and the constraint you asked for. Next time, init uses the locked version, even if a newer one matches. `terraform init -upgrade` moves the lock forward.

<div class="compare">

🦀 **Rust:** `rand = "0.8"` in `Cargo.toml` (a caret constraint), exact versions in `Cargo.lock`, `cargo update` to move on.
🔴 **Terraform:** `version = "~> 3.6"` in `required_providers`, exact versions in `.terraform.lock.hcl`, `terraform init -upgrade` to move on.

Like `Cargo.lock` for a binary, **commit the lock file** in real projects. (In this course it's git-ignored, because every quest is its own little project.)

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **The local name vs. the source.** In `random = { source = "hashicorp/random" }` the key `random` is the *local name* — the prefix of resource types. Keep them the same.
- **`required_version` is about the CLI**, not about providers.
- **Changed a constraint and init complains** that the locked version doesn't match? Run `terraform init -upgrade`.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/01_landfall/02_familiars`

Add the `terraform` block: Terraform `>= 1.7`, `local` `~> 2.5`, `random` `~> 3.6`. A `check.sh` Oracle asks `terraform providers` what your ritual requires. Afterwards, open `.terraform.lock.hcl` and see what init recorded.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `terraform { required_version = ">= 1.7"  required_providers { name = { source = "ns/name", version = "~> X.Y" } } }`
- `terraform init` · `terraform init -upgrade` · `terraform providers` · `terraform version`
- `.terraform/` = downloaded plugins (ignore) · `.terraform.lock.hcl` = pinned versions (commit)

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the shape</summary>

```hcl
terraform {
  required_version = "..."
  required_providers {
    local = {
      source  = "..."
      version = "..."
    }
    # random = { ... }
  }
}
```

</details>
<details class="hint"><summary>Hint 2 — formatting</summary>

The fmt gate wants the `=` signs in a group of arguments aligned. Don't do it by hand: run `terraform fmt` in the quest folder.

</details>
