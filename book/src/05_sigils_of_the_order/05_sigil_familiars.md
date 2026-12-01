# ⚔️ 5.5 — The Sigil's Familiars

> *"A sigil may name the familiars it needs. It may not summon them. Familiars answer only to the mage who holds the whole ritual."*

## ⚡ The Concept

Two different things are easy to confuse:

| Block | Says | Where |
|---|---|---|
| `terraform { required_providers { … } }` | *which* providers this module needs, from which source, which versions it works with | **every** module, root and child |
| `provider "x" { … }` | *how* to configure a provider: region, credentials, endpoint | **only the root** |

### Child modules declare

A child module lists its providers just like the root does:

```hcl
# modules/outpost/main.tf
terraform {
  required_version = ">= 1.7"
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}
```

Terraform combines the constraints of all modules — root and children — and picks one version that satisfies every one of them. That's why a module published for many teams usually states only a **lower bound** (`>= 3.6`) and leaves the pinning to the root and its lock file. (In this course every module uses the same `~>` constraints, for simplicity.)

Without `required_providers`, Terraform guesses `hashicorp/<name>` with *any* version. That happens to work for `hashicorp/random` and silently breaks for `kreuzwerker/docker` or `integrations/github`, which the guess gets wrong.

### The root configures — and passes down

Provider configurations live in the root. A child module automatically receives the root's **default** configuration of each provider (the one without `alias`). If you need to hand it a different one, pass it explicitly:

```hcl
provider "aws" { region = "eu-west-1" }
provider "aws" {
  alias  = "us"
  region = "us-east-1"
}

module "cdn" {
  source    = "./modules/cdn"
  providers = { aws = aws.us }   # inside the module, "aws" means aws.us
}
```

(A module that needs *two* configurations of the same provider declares them with `configuration_aliases = [aws.primary, aws.replica]` in its `required_providers`.)

### Why provider blocks in child modules hurt

Modules from before Terraform 0.13 often contain their own `provider` blocks. Terraform still runs them as **legacy modules**, with two nasty limits:

1. They can't be used with `count`, `for_each` or `depends_on` — *"Module is incompatible with count, for_each, and depends_on"*.
2. Removing the module call later is a trap: its resources must be destroyed, but the provider configuration that could destroy them was *inside* the module you just removed.

<div class="compare">

🦀 **Rust:** a library crate declares its dependencies in `Cargo.toml` with loose ranges; it never initialises the global logger or picks the async runtime — the *binary* does that, once, in `main`.
🔴 **Terraform:** a child module declares `required_providers`; only the root writes `provider` blocks. Same reason: the configuration is the application's decision, not the library's.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **`version` inside a `provider` block** is the pre-0.13 way. It's deprecated; the constraint belongs in `required_providers`.
- **An empty `provider "random" {}` in a child module** is only a warning ("Redundant empty provider block") — but delete it anyway.
- **`terraform providers`** shows the tree of who requires what. When a version conflict appears, that tree tells you which module is to blame.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/05_sigils_of_the_order/05_sigil_familiars`

The root calls an old-style outpost sigil with `for_each`, and the Engine refuses. Remove the sigil's `provider` block and give it a proper `terraform` block with `required_version` and `required_providers` (`local ~> 2.5`, `random ~> 3.6`). The Oracle reads `terraform providers` to check what the sigil declares — run it yourself before and after.

</div>

## 📜 The Grimoire

<div class="grimoire">

- Every module: `terraform { required_providers { x = { source = "…", version = "…" } } }`
- Only the root: `provider "x" { … }`
- Explicit passing: `module "m" { providers = { x = x.alias } }`
- Multiple configs in a module: `configuration_aliases = [x.a, x.b]`
- `terraform providers` — the requirements tree

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the provider block</summary>

Delete the whole `provider "random" { … }` block from `modules/outpost/main.tf`. Run `just quest` again: the Engine is happy now, but the Oracle isn't.

</details>
<details class="hint"><summary>Hint 2 — the terraform block</summary>

It is the same `terraform { … }` block as at the top of the root `main.tf`. A child module may (and should) have one too.

</details>
