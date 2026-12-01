# ⚔️ 2.2 — Threads of Fate

> *"The Engine does not read your ritual from top to bottom. It sees threads between things — and where it sees none, it assumes there are none."*

## ⚡ The Concept

### Addresses

Every resource instance has an **address**, the name the state knows it by:

| Address | Meaning |
|---|---|
| `local_file.census` | resource of type `local_file`, name `census`, in the root module |
| `data.local_file.census_readback` | a **data source** (prefix `data.`) |
| `local_file.dome[0]` | instance 0 of a resource with `count` (Chapter 4) |
| `local_file.dome["north"]` | instance `"north"` of a resource with `for_each` (Chapter 4) |
| `module.settlement.local_file.dome` | a resource inside a module (Chapter 5) |

You type addresses on the command line (`state show`, `-replace=…`, `state mv`) and in `moved`/`removed`/`import` blocks. Quote them in your shell when they have brackets: `'local_file.dome["north"]'`.

### The dependency graph

Before acting, the Engine builds a **graph**: an edge from A to B whenever B's configuration *references* A. Then it walks the graph, running everything that has no unfinished dependencies **in parallel** (10 at a time by default). Creation goes in dependency order; destruction in reverse.

```hcl
data "local_file" "census_readback" {
  filename = local_file.census.filename   # ← a reference: an edge in the graph
}
```

That reference is an **implicit dependency**: you never say "after", the data flow says it for you. Try `terraform graph` to see the graph (paste the output into an online Graphviz viewer).

### Data sources are read while scrying

A **data source** (`data "…" "…" {}`) *reads* something instead of managing it. If all its arguments are known during `plan`, the Engine reads it **during the plan**, before anything is created. If one of its arguments depends on something not yet created, the read is postponed to `apply`, right after that thing exists.

So `filename = "${path.module}/out/census.txt"` (a fixed string) gets read at plan time and fails: the file doesn't exist yet. `filename = local_file.census.filename` makes it wait.

### `depends_on`: the explicit thread

Sometimes the dependency is real but no value flows: one resource relies on a *side effect* of another (a script that writes a file, a permission that must exist before a service can start, a policy attached elsewhere). Then you state it explicitly:

```hcl
data "local_file" "ignition_log" {
  filename   = "${path.module}/out/ignition.log"
  depends_on = [terraform_data.ignition]
}
```

`depends_on` takes a list of whole resources (or modules), not attributes.

### Why it's a last resort

- It hides *why* the dependency exists; a reference documents itself.
- On a **data source** it makes the read wait for apply **every time** that resource has any change pending, so values show up as `(known after apply)` and everything downstream gets noisier plans.
- On a **module** it makes *everything* in the module wait for *everything* listed.

First look for a value to reference, even an indirect one (passing a path through `terraform_data.input` and reading `terraform_data.x.output` is a reference too). Use `depends_on` when there truly is none, and add a comment saying what the hidden dependency is.

<div class="compare">

🦀 **Rust:** the borrow checker sees data flow, so `let b = f(&a);` can't run before `a` exists. A side effect through a global (a file on disk, a `static mut`) is invisible to it; then *you* must order things.
🔴 **Terraform:** references are the data flow the Engine sees; `depends_on` is you ordering things by hand for side effects it can't see.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Typing a path or name twice** instead of referencing it: works on the second apply, fails on a fresh planet. Always test from empty (that's what `terraform test` does).
- **`depends_on` everywhere "to be safe"** makes plans slower and noisier and hides the real structure.
- **Cycles.** If A references B and B references A, the Engine refuses: `Error: Cycle: …`. Break the loop by deriving both from a third value (a variable or local).
- **`provisioner` blocks** (seen here) run shell commands. They are a last resort too: they're not part of the plan, and Terraform can't see what they did.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/02_memory_of_the_planet/02_threads_of_fate`

The ritual fails on an empty planet. Fix the census readback with a reference, and the ignition log with an explicit `depends_on`. Run `terraform plan` first and read which data source fails and why.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `type.name` · `data.type.name` · `type.name[0]` · `type.name["key"]` · `module.m.type.name`
- reference = implicit dependency (preferred) · `depends_on = [type.name]` = explicit
- data source with only known arguments → read at **plan** time
- `terraform graph` · `terraform apply -parallelism=N`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the error</summary>

`no such file or directory` during plan: the Engine read the file *before* creating it. Which of its arguments could depend on a resource instead?

</details>
<details class="hint"><summary>Hint 2 — census</summary>

`local_file.census` exports `filename`. Use it as the data source's `filename`.

</details>
<details class="hint"><summary>Hint 3 — ignition</summary>

Keep the filename as it is and add one line to `data.local_file.ignition_log`: `depends_on = [ … ]` with the resource whose provisioner writes the log.

</details>
