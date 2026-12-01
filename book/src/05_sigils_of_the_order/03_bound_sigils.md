# ⚔️ 5.3 — Bound Sigils

> *"The surveyor's sigil does not know habitats exist. The habitat sigil does not know how sites are chosen. Bound by a single line of ink, together they found a town."*

## ⚡ The Concept

### Output → input

Composition is nothing new: one module's **output** is passed as another module's **input**.

```hcl
module "survey" {
  source = "./modules/survey"
}

module "habitat" {
  source = "./modules/habitat"
  name   = "Ares"
  site   = module.survey.site      # ← the binding
}
```

That reference is also a **dependency**: the Engine knows `habitat` needs `survey`'s `site`, so it creates the survey resources first. Just like references between resources, you never write the order yourself.

The graph is finer than "module A before module B". Every input variable and every output of a module is its own node in the graph, so a resource in `habitat` waits only for the outputs it actually uses — not for everything in `survey`.

### Pass objects, match types

The habitat's `site` input is typed as an object:

```hcl
variable "site" {
  type = object({
    name      = string
    latitude  = number
    longitude = number
  })
}
```

The survey's `site` output produces exactly that shape — that is the contract between the two. If they don't match, the error points at the module call: *"Invalid value for input variable"*.

### Flat is better than nested

A module *can* call other modules (nested modules), but deep trees are hard to read, hard to test and hard to refactor. The common, healthy pattern is a **flat root that wires small modules together**: each module does one thing and gets what it needs *passed in*, instead of creating it itself. The root is where the architecture is visible.

`depends_on = [module.x]` exists for module blocks too, but it makes *everything* in the module wait for *everything* in `x`. Prefer real references; reach for `depends_on` only for dependencies Terraform can't see.

<div class="compare">

🦀 **Rust:** `let site = survey(); let hab = habitat("Ares", &site); relay(&[hab.address]);` — small functions, data flows through return values, and the type checker verifies each handoff.
🔴 **Terraform:** the same, but you write it as declarations in any order. The references *are* the data flow, the Engine derives the order, and the variable `type` is the checked contract.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Hard-coding instead of binding.** Typing the site name into the habitat call works today and breaks the moment the survey changes.
- **Cycles.** If `survey` needed an output of `habitat` while `habitat` needs `survey`, the Engine reports a cycle. Split one of the modules.
- **A list of one.** `messages` is `list(string)`; a single string needs brackets: `[module.habitat.address]`.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/05_sigils_of_the_order/03_bound_sigils`

Three complete sigils: `survey` → `habitat` → `relay`. Call all three from the root and bind them: the habitat is built on the survey's site, the relay broadcasts the habitat's address. Then echo the address and the relay's path. Run `terraform graph` afterwards if you're curious how the Engine sees it.

</div>

## 📜 The Grimoire

<div class="grimoire">

- Bind: `input = module.<other>.<output>`
- A module with no required inputs: `module "x" { source = "…" }`
- Object inputs: `type = object({ … })` — the contract between modules
- Prefer references over `depends_on = [module.x]`
- Flat root, small modules, dependencies passed in

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — survey</summary>

The survey needs nothing but its source: `module "survey" { source = "./modules/survey" }`.

</details>
<details class="hint"><summary>Hint 2 — habitat and relay</summary>

The habitat's `site` is `module.survey.site`. The relay's `messages` is a list containing `module.habitat.address`. Both get `out_dir = "${path.module}/out"`.

</details>
