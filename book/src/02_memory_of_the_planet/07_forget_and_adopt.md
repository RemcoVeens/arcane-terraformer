# ⚔️ 2.7 — Forget and Adopt

> *"Not everything the Engine made must die when it leaves the ritual. And not everything on the planet was made by the Engine."*

## ⚡ The Concept

### `removed`: stop managing, don't destroy (Terraform 1.7+)

Delete a resource block and the Engine destroys the object. Sometimes that's wrong: another team takes it over, it moves to another Terraform configuration, or it must simply outlive this one. Then:

```hcl
removed {
  from = local_file.old_relay

  lifecycle {
    destroy = false
  }
}
```

The resource block itself is gone; the `removed` block takes its place. The plan says

```
 # local_file.old_relay will no longer be managed by Terraform, but will not be destroyed
```

and after apply, the address is gone from state while the object lives on. (`destroy = true` is also allowed: then it's just an explicit, reviewable "yes, destroy this".)

### `import`: adopt something that already exists (Terraform 1.5+)

The opposite: an object exists (made by hand, by a script, by another config) and you want Terraform to manage it from now on.

```hcl
import {
  to = random_string.dome_code
  id = "R3dD0m3s"
}

resource "random_string" "dome_code" {
  length = 8
}
```

The `id` is whatever the provider uses to find the object: an AWS instance id, a bucket name, a file path… Each resource type's documentation has an **Import** section that says what. The plan shows `will be imported`, then any difference between the real object and your configuration as an update or replacement. **Your goal is a plan with "1 to import, 0 to add, 0 to change, 0 to destroy".**

Don't know the arguments yet? Let the Engine write them:

```bash
terraform plan -generate-config-out=generated.tf
```

writes a resource block for every `import` without one. Review it, clean it up, keep it.

### Not every resource can be imported

Import needs the provider to read an object from just an id. Some resource types can't: `local_file`, `random_pet` and `terraform_data` don't support it ("Resource Import Not Implemented"). `random_string`, `random_password`, `random_id` and `random_integer` do: their id *is* the value. Always check the docs before you plan a migration around import.

### The old way: `terraform import`

```bash
terraform import random_string.dome_code R3dD0m3s
```

Does the same immediately, in state, without a plan or review. The `import` block is the modern, reviewable way, and works in CI. (Also `terraform state rm` for `removed`: quest 2.8.)

<div class="compare">

🦀 **Rust:** `removed { destroy = false }` is `std::mem::forget(x)`: you stop owning it, its destructor never runs, the object lives on. `import` is `unsafe { Box::from_raw(ptr) }`: you take ownership of something you didn't allocate, and from now on *you* drop it.
🔴 **Terraform:** after `removed`, Terraform never touches the object again; after `import`, `terraform destroy` will destroy it.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Deleting the block is not forgetting.** Without a `removed` block, the next apply destroys it.
- **Import into a config that doesn't match** → the plan shows "1 to import" *plus* a replacement. Fix the config until only the import is left.
- **Imported objects are fully managed**: `terraform destroy` now destroys them. That's the point, but tell their previous owner.
- **Two configs importing the same object** both think they own it. Exactly one owner per object.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/02_memory_of_the_planet/07_forget_and_adopt`

Replace the old relay's resource block with a `removed` block that keeps its file, and adopt the settlers' dome code with an `import` block. The Gatekeepers check the code; the Oracle casts `legacy/` and checks your plan forgets, imports, and destroys nothing.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `removed { from = ADDR  lifecycle { destroy = false } }` (1.7+) → plan: `forget`
- `import { to = ADDR  id = "…" }` (1.5+) → plan: `will be imported`
- `terraform plan -generate-config-out=generated.tf`
- CLI predecessors: `terraform import ADDR ID` · `terraform state rm ADDR`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — removed</summary>

Delete the whole `resource "local_file" "old_relay" { … }` block and put a `removed` block in its place. `from` is an address, no quotes.

</details>
<details class="hint"><summary>Hint 2 — import</summary>

An `import` block has two arguments: `to` (an address, no quotes) and `id` (a string). Put it right above the resource. Then `terraform plan` should say "1 to import" for it, not "1 to add".

</details>
