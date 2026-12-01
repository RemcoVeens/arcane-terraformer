# ⚔️ 5.0 — The First Sigil

> *"The master mage did not build the second habitat. She drew a circle, wrote 'habitat' in it, and the pattern of the first one answered."*

## ⚡ The Concept

### Every folder is a module

A **module** is simply a folder of `.tf` files. You have been writing modules all along:

- The **root module** is the folder you run `terraform` in. It is where state lives and where `plan`/`apply` start.
- A **child module** is any module that another module *calls* with a `module` block. Its `.tf` files are loaded only through that call.

By convention child modules that belong to one project live in a `modules/` subfolder:

```text
05_sigils_of_the_order/00_first_sigil/
├── main.tf               ← root module
└── modules/
    └── habitat/
        └── main.tf       ← child module
```

### Calling a module

```hcl
module "alpha" {
  source  = "./modules/habitat"   # where the module's code is
  name    = "alpha"                # its input variables…
  out_dir = "${path.module}/out"   # …are arguments of the module block
}

output "alpha_path" {
  value = module.alpha.path        # its outputs: module.<NAME>.<OUTPUT>
}
```

- `"alpha"` is the **local name** of this *call* (an instance of the module), not of the module itself. Call the same `source` twice with different names and you get two independent copies of everything inside.
- `source` must be a literal string — no variables. Terraform needs to know the code before it can evaluate anything.
- Every resource inside gets an address prefixed with the call: `module.alpha.local_file.habitat`. That is what `terraform state list` shows.

### `terraform init`, again

Modules are *installed* by `terraform init`, just like providers. For a local path nothing is copied — `init` only records it in `.terraform/modules/modules.json`. But until you've run it, every other command stops with:

```text
Error: Module not installed
  This module is not yet installed. Run "terraform init" to install all modules required by this configuration.
```

Rule of thumb: **added or changed a `module` block's `source` → run `init`.**

<div class="compare">

🦀 **Rust:** a function. `fn habitat(name: &str, out_dir: &Path) -> Habitat` — parameters in, return value out, the body is private.
🔴 **Terraform:** a module. `variable` blocks are the parameters, `output` blocks the return value, the resources are the body. `module "alpha" { … }` is the call — except a Terraform "call" creates *real things* that live on, each with its own address in state.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **`path.module` inside a child module** is the *child's* folder (`./modules/habitat`), not the root's. That's why our habitat sigil takes an `out_dir` input instead of guessing where to write.
- **Forgetting `init`.** "Module not installed" means exactly that. The quest runner always inits for you; your own `terraform plan` doesn't.
- **Copy-pasting the resources instead of calling the module.** Two copies drift apart. One sigil, many calls.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/05_sigils_of_the_order/00_first_sigil`

Read `modules/habitat/main.tf`, then call it twice from the root — as `alpha` and as `beta` — and echo both habitat paths as outputs. Afterwards, `terraform init && terraform apply` yourself and run `terraform state list`: look at the addresses.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `module "<name>" { source = "./modules/x"  <input> = <value> }`
- Read an output: `module.<name>.<output>`
- Resource address inside: `module.<name>.<type>.<resource_name>`
- Local sources start with `./` or `../`
- New or changed `source` → `terraform init`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the shape</summary>

A module block looks like a resource block with **one** label, plus a `source` argument. Every `variable` of the child module that has no default becomes a required argument.

</details>
<details class="hint"><summary>Hint 2 — alpha</summary>

```hcl
module "alpha" {
  source  = "./modules/habitat"
  name    = "..."
  out_dir = "${path.module}/out"
}
```

Then `output "alpha_path" { value = module.alpha.??? }` — the habitat sigil has one output; look up its name.

</details>
