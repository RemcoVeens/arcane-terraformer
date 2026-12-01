# ⚔️ 6.6 — Voices from Orbit

> *"The Orbital Guild keeps its own memory and lets no colony write in it. But at the top of every memory is a page anyone may read: the outputs. That page is the Guild's promise."*

## ⚡ The Concept

### Splitting into stacks

One giant ritual for everything is slow to plan, risky to apply (one typo can touch everything) and impossible to share between teams. So real setups are split into **stacks**: separate root modules, each with its own state. The network team owns `network/`, your team owns `app/`, and `app/` needs to know the network's subnet IDs.

### `terraform_remote_state`

The built-in data source `terraform_remote_state` reads **another stack's state** and gives you its root **outputs**:

```hcl
data "terraform_remote_state" "orbital" {
  backend = "local"
  config = {
    path = "${path.module}/orbital/terraform.tfstate"
  }
}

locals {
  frequency = data.terraform_remote_state.orbital.outputs.relay_frequency_mhz
}
```

- `backend` and `config` are the same settings the other stack uses in its own backend block. At work:

  ```hcl
  data "terraform_remote_state" "network" {
    backend = "s3"
    config = {
      bucket = "acme-terraform-state"
      key    = "network/prod/terraform.tfstate"
      region = "eu-west-1"
    }
  }
  # data.terraform_remote_state.network.outputs.private_subnet_ids
  ```

- Only **outputs** are visible, never the other stack's resources. Its outputs are its public interface.
- Optional: `workspace = "prod"` reads another workspace of that stack (the default is `"default"`, not your current one). `defaults = { … }` gives fallbacks for outputs that don't exist (yet).
- It's read during plan, like every data source, so the values are known while you scry.
- If the other state doesn't exist, the plan stops with *"Unable to find remote state"*. **Cast the other stack first.**

You don't need to list `terraform` in `required_providers` (it's built in), but you may: `source = "terraform.io/builtin/terraform"`.

### Alternatives

`terraform_remote_state` needs **read access to the whole state file** — including every secret in it — just to see the outputs. Many teams therefore prefer to share values in a less privileged way: the producing stack writes them to a parameter store (AWS SSM, Azure App Configuration, Consul), or the consumer looks the real thing up with a normal data source (`data "aws_vpc"` by tag). HCP Terraform has `tfe_outputs`, which exposes only outputs.

<div class="compare">

🦀 **Rust:** a crate exposes its `pub` items; the rest is private, and you depend on the public API only.
🔴 **Terraform:** a stack exposes its outputs; `terraform_remote_state` sees only those. Treat outputs that others read like a public API: renaming one breaks the stacks downstream.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **"Unable to find remote state"**: the other stack was never applied (or you point at the wrong path / key / workspace).
- **Unsupported attribute on `.outputs`**: the other stack has no such output — or it was added to the code but not yet *applied*. Only applied outputs are in state.
- **Implicit coupling.** Nothing stops the Guild from deleting an output you depend on. Agree on outputs, version them like an API.
- **Relative paths.** In `config`, use `${path.module}` for local paths so the ritual works wherever it's run from.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/06_many_worlds/06_voices_from_orbit`

First cast the orbital stack in `orbital/` — it gets its own `orbital/terraform.tfstate`. Then, in the quest folder, read its outputs with `terraform_remote_state` and write the uplink message. The Gatekeepers read the real orbital state, so the station name they expect is the one *your* orbital cast picked. Afterwards try `terraform plan` in both folders: two stacks, two memories.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `data "terraform_remote_state" "x" { backend = "…"  config = { … } }`
- `data.terraform_remote_state.x.outputs.NAME`
- optional: `workspace = "prod"` · `defaults = { NAME = … }`
- only root **outputs** · needs read access to the whole state
- apply the producer first

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — "Unable to find remote state"</summary>

There's no `orbital/terraform.tfstate` yet. `cd orbital && terraform init && terraform apply`, then come back.

</details>
<details class="hint"><summary>Hint 2 — the data block</summary>

```hcl
data "terraform_remote_state" "orbital" {
  backend = "local"
  config = {
    path = "…/orbital/terraform.tfstate"
  }
}
```

A `local` for `data.terraform_remote_state.orbital.outputs` saves a lot of typing.

</details>
<details class="hint"><summary>Hint 3 — the docking port</summary>

`docking_ports` is a map. The dev port is `….outputs.docking_ports["dev"]`.

</details>
