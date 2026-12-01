# ⚔️ 5.7 — Recarving Without Unmaking

> *"The Order wanted the old habitat rebuilt in the new style. The careless mage tore it down and built a new one; the colonists woke up in a stranger's house with a stranger's name. The wise mage changed only the words — and told the planet where each thing had gone."*

## ⚡ The Concept

### Moving code moves addresses

The Memory of the Planet tracks every object by its **address**. Move a resource into a module and its address changes:

```text
local_file.habitat   →   module.hab.local_file.habitat
```

For the Engine that is not a move: the old address vanished from the configuration (→ **destroy**), a new one appeared (→ **create**). For a file that's harmless. For a database, it's a disaster — and the plan says so plainly, if you read it:

```text
  # local_file.habitat will be destroyed
  # module.hab.local_file.habitat will be created
Plan: 3 to add, 0 to change, 3 to destroy.
```

### `moved` blocks

You met `moved` in [2.6 New Names](../02_memory_of_the_planet/06_new_names.md) (renames) and [4.3 The Shifting Count](../04_multiplying_sigil/03_shifting_count.md) (instance keys). It works across module boundaries too:

```hcl
moved {
  from = random_pet.habitat_name
  to   = module.hab.random_pet.name
}
```

Now the plan says:

```text
  # random_pet.habitat_name has moved to module.hab.random_pet.name
Plan: 0 to add, 0 to change, 0 to destroy.
```

That last line is the goal of every refactor. Anything else, and you're not refactoring — you're changing infrastructure.

`moved` handles every kind of address change:

| From | To |
|---|---|
| `local_file.x` | `module.hab.local_file.x` (into a module) |
| `module.hab` | `module.habitat` (rename a module call — moves everything inside) |
| `module.dome` | `module.dome["hearth"]` (add `for_each` to an existing call) |
| `module.a.local_file.x` | `local_file.x` (out of a module) |

### Same address isn't enough — same arguments too

`moved` keeps the object, but the Engine still compares its arguments with the new code. If the new module computes a different `filename` (for example `out/habitat.txt` instead of `./out/habitat.txt`), the object is moved *and then replaced*. The refactored module must produce exactly the same values. Here that's why the sigil takes `out_dir` — the root passes `"${path.module}/out"`, which gives the same `./out/…` as before.

### Keep the `moved` blocks

A `moved` block only does something the first time a state that still has the old address is planned. Your laptop, CI, the staging and production workspaces each apply it at their own time — so leave it in place. For modules other teams consume, removing a `moved` block is a breaking change.

The command-line alternative, `terraform state mv`, does the same move *immediately and only in one state*, unreviewed. `moved` blocks are code: reviewed, planned, and applied everywhere.

<div class="compare">

🦀 **Rust:** moving a function into a module breaks callers; `pub use old_path::habitat;` re-exports it so old paths keep working while everyone migrates.
🔴 **Terraform:** moving a resource into a module breaks the *state*; a `moved` block is the re-export — old addresses keep resolving until every state has been migrated.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Read the summary line.** `0 to destroy` or it isn't done. With a `random_pet` in the mix, a destroy also means a *new name*: the colonists notice.
- **`path.module` inside the module** is `./modules/habitat` — moving a path expression into a module changes its value. Pass the directory in.
- **The Gatekeepers clean up after themselves.** `just quest` runs `terraform test`, which writes and then deletes `out/habitat.txt` — the same files your own `apply` made. Your next `terraform plan` then shows them as "will be created": that's drift caused by the test, not by your refactor. The Oracle works in a scratch folder, so it isn't fooled.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/05_sigils_of_the_order/07_recarving`

The ritual is live. First `terraform init && terraform apply` it yourself and note the habitat's name. Then replace the three resources by one call to the habitat sigil, point the output at the module, and add three `moved` blocks. `terraform plan` must show three moves and `0 to add, 0 to change, 0 to destroy`; apply, and the name is unchanged. The Oracle replays this on a fresh copy of the old ritual and rejects any destroy.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `moved { from = <old address>  to = module.<name>.<type>.<name> }`
- Plan says `has moved to` + `0 to destroy` = a true refactor
- Works for: into/out of modules, renaming calls, adding `for_each` (`module.x` → `module.x["k"]`)
- Keep `moved` blocks; prefer them over `terraform state mv`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the module call</summary>

```hcl
module "hab" {
  source  = "./modules/habitat"
  out_dir = "${path.module}/out"
}
```

The sigil's `prefix` already defaults to `"hab"`, like the old ritual. Delete the three old resources and change `output "habitat_name"` to `module.hab.name`.

</details>
<details class="hint"><summary>Hint 2 — what moved where?</summary>

Compare the names: the old `random_pet.habitat_name` is called `name` inside the sigil. The two files kept their names (`habitat`, `logbook`).

</details>
<details class="hint"><summary>Hint 3 — the Oracle still sees destroys</summary>

Read which address it lists. "will be destroyed" + "will be created" → a missing or misspelled `moved`. "must be replaced" → the moved object's arguments differ; compare the filenames.

</details>
