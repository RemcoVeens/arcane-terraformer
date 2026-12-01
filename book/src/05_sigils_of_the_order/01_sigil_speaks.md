# ⚔️ 5.1 — The Sigil Speaks

> *"A sigil that cannot be told anything builds the same hut forever. A sigil that tells you nothing back is a hut with no door."*

## ⚡ The Concept

### Inputs are variables

Inside a child module, inputs are ordinary `variable` blocks — the same ones you know from Chapter 1. The difference is *who answers them*: not `-var` or a `.tfvars` file, but the **arguments of the `module` block** that calls it.

```hcl
# modules/greenhouse/variables.tf
variable "name" {
  description = "Name of the greenhouse."
  type        = string                 # no default → the caller MUST pass it
}

variable "crops" {
  description = "What grows inside."
  type        = list(string)
  default     = ["potato"]             # default → the caller MAY pass it
}
```

```hcl
# root main.tf
module "eden" {
  source = "./modules/greenhouse"
  name   = "Eden"
  crops  = ["potato", "algae"]
}

module "sprout" {
  source = "./modules/greenhouse"
  name   = "Sprout"                    # crops → default ["potato"]
}
```

Types work as before: the caller's value is converted to the declared type (a string `"200"` becomes the number `200`), or rejected with an error pointing at the module block.

### Outputs are the only way out

The root can **not** read `module.eden.local_file.greenhouse` or `module.eden.local.daily_yield_kg`. A child module's resources, locals and variables are private. The caller sees exactly the `output` blocks — nothing more:

```hcl
# modules/greenhouse/outputs.tf
output "daily_yield_kg" {
  description = "Food produced per sol, in kg."
  value       = local.daily_yield_kg
}
```

```hcl
# root
output "eden_yield" { value = module.eden.daily_yield_kg }
```

`module.eden` on its own is an *object* with one attribute per output — handy in `for` expressions later.

### The standard file layout

Not required by Terraform (it reads every `.tf` file in the folder), but every team and every published module uses it:

| File | Contents |
|---|---|
| `main.tf` | resources, locals, the `terraform` block |
| `variables.tf` | every `variable` |
| `outputs.tf` | every `output` |

<div class="compare">

🦀 **Rust:** `struct GreenhouseArgs { name: String, crops: Vec<String>, area_m2: f64 }` with `..Default::default()` for the fields you don't care about — and the function returns a struct with only the `pub` fields you chose.
🔴 **Terraform:** `variable` blocks are the args struct; a `default` makes a field optional; `output` blocks are the return struct. There is no `pub`: anything not in an output is unreachable.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **"An argument named X is not expected here"** — the module has no `variable "X"`. Note that this already fails `terraform init`, not just `validate`: init has to read the module calls.
- **"The argument X is required"** — the module has a variable without a default, and the call doesn't pass it.
- **Inside the module, it's `var.name`; outside, it's an argument `name = …`.** You never write `var.` in a module block's argument *names*.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/05_sigils_of_the_order/01_sigil_speaks`

The root is done; the greenhouse sigil's `main.tf` is done. Give the sigil its four inputs (`variables.tf`) and two outputs (`outputs.tf`), so that both calls in the root work — one with every input, one with only the required ones. The Gatekeepers also test the sigil *on its own*: its defaults must make sense without any root at all.

</div>

## 📜 The Grimoire

<div class="grimoire">

- Input: `variable "x" { type = …  default = … }` in the child → argument `x = …` in the `module` block
- No `default` = required · `default` = optional
- Output: `output "y" { value = … }` in the child → `module.<name>.y` in the caller
- `module.<name>` = an object of all its outputs
- Layout: `main.tf` · `variables.tf` · `outputs.tf`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — which variables?</summary>

`modules/greenhouse/main.tf` uses `var.name`, `var.crops`, `var.area_m2` and `var.out_dir`. The root's `sprout` call only passes `name` and `out_dir` — so those two have no default, and the other two must.

</details>
<details class="hint"><summary>Hint 2 — types</summary>

`crops` is `list(string)` with `default = ["potato"]`; `area_m2` is `number` with `default = 100`.

</details>
<details class="hint"><summary>Hint 3 — outputs</summary>

```hcl
output "path" {
  description = "..."
  value       = local_file.greenhouse.filename
}
```

and the same shape for `daily_yield_kg`, whose value is a `local.` you can find in `main.tf`.

</details>
