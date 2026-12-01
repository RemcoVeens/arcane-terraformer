# ⚔️ 5.2 — A Well-Carved Sigil

> *"The apprentice's sigil worked — if you knew its secrets. The master's sigil worked for strangers. That is the whole difference."*

## ⚡ The Concept

A module is an **API**. Its callers are other people (or you, in six months) who will not read its `main.tf`. Three design decisions matter most.

### 1. Required vs optional inputs

| Make it… | When | How |
|---|---|---|
| **required** | there is no value that is right for most callers: a name, a network ID, an output folder | no `default` |
| **optional** | 90 % of callers want the same thing | `default = <the common value>` |

A required input that almost everyone sets to the same value is noise at every call site. An optional input with a *dangerous* default (public access on, deletion protection off) is a trap. Choose defaults that are **safe and common**.

Two more tools:

```hcl
variable "cycle_seconds" {
  type     = number
  default  = 30
  nullable = false   # caller passing null gets the default instead of null
}

variable "lights" {
  type = object({
    colour = optional(string, "red")   # optional attributes inside objects
    blink  = optional(bool, false)
  })
  default = {}
}
```

And `validation` blocks (Chapter 4) belong in modules more than anywhere: they turn a stranger's mistake into a clear error at the call site instead of a weird failure three resources deep.

### 2. Outputs are the public API

Callers may only use what you output. That is a *feature*: you can rename a resource inside, split it in two, or swap a provider — as long as the outputs stay the same, no caller breaks.

- Output what callers will need: IDs, names, paths, connection strings.
- Give every output a `description`.
- Removing or renaming an output is a **breaking change** for every caller.

### 3. Secrets stay marked

Some values are **sensitive** (passwords, keys). Terraform tracks that: `random_password.code.result` is sensitive, and anything computed from it is too. A **root** module output that contains a sensitive value must say `sensitive = true`, or the Engine refuses to plan:

```text
Error: Output refers to sensitive values
```

Inside a child module that error doesn't fire — but mark the output `sensitive = true` anyway. It documents the secret in the module's API, and the moment someone tests or runs the module on its own (as the root), it is required.

### Documenting the API

Since the API is just `variable` and `output` blocks with descriptions, tools can generate the documentation. The common one is [`terraform-docs`](https://terraform-docs.io): `terraform-docs markdown table ./modules/airlock` writes a README table of inputs and outputs. Optional, but you'll see it in many repositories.

<div class="compare">

🦀 **Rust:** fields are private by default; `pub` is a promise. `#[non_exhaustive]`, `Default`, builder patterns — all ways to keep an API stable while the inside changes.
🔴 **Terraform:** resources are private, outputs are the `pub` items. Defaults are the `Default` impl. Removing an output is like removing a `pub fn`: semver-major.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **`module.x.local_file.y`** — "This object does not have an attribute named local_file". You can't reach inside; add an output.
- **Outputting a whole resource** (`value = local_file.door`) works, but then *every* attribute of it is your API. Output the specific values.
- **A default that hides a decision.** If getting it wrong is expensive, make it required.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/05_sigils_of_the_order/02_well_carved_sigil`

The root shows how the Order *wants* to use the airlock sigil. Fix the sigil, one error at a time: give `cycle_seconds` a sensible default, add a `door_path` output (and use it in the root instead of reaching inside), and mark the door code as sensitive. The Gatekeepers call the sigil from the root *and* test it on its own.

</div>

## 📜 The Grimoire

<div class="grimoire">

- Required: no `default` · optional: `default = …` · never null: `nullable = false`
- Optional object attributes: `optional(type, default)`
- Outputs = the public API; every one with a `description`
- Secret output: `sensitive = true`
- `terraform-docs markdown table <dir>` → README of inputs/outputs

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the default</summary>

Add `default = 30` to `variable "cycle_seconds"` in `modules/airlock/variables.tf`. The `south` call still passes `90` and overrides it.

</details>
<details class="hint"><summary>Hint 2 — door_path</summary>

In `modules/airlock/outputs.tf`:

```hcl
output "door_path" {
  description = "..."
  value       = local_file.door.filename
}
```

and in the root: `[module.north.door_path, module.south.???]`.

</details>
<details class="hint"><summary>Hint 3 — the code</summary>

The error says *"annotate the output value as sensitive"* — add `sensitive = true` to `output "code"` in the sigil.

</details>
