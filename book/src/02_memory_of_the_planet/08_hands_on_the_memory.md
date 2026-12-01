# ⚔️ 2.8 — Hands on the Memory

> *"Blocks are the written law. But a Terraformer must also know how to reach into the Memory with bare hands — carefully, and with a backup."*

## ⚡ The Concept

### The `terraform state` commands

| Command | Does | Block equivalent |
|---|---|---|
| `terraform state list` | list addresses | — |
| `terraform state show ADDR` | show one resource | — |
| `terraform state mv OLD NEW` | rename an address in state | `moved` |
| `terraform state rm ADDR` | forget an address (object stays) | `removed { lifecycle { destroy = false } }` |
| `terraform import ADDR ID` | adopt an object | `import` |
| `terraform state pull` / `push` | download / upload the raw state | — |

They act **immediately**: no plan, no review, no record in git of what was done. Each one writes a backup first (`terraform.tfstate.<timestamp>.backup` for local state).

### When to use which

Prefer the **blocks**: they're code. They get reviewed, they run in CI, they apply to *every* copy of the state (dev, staging, prod, a colleague's sandbox), and the plan shows their effect before anything happens.

Use the **commands** when blocks can't help: a one-off repair after a failed apply, splitting one state into two (`state rm` here, `import` there), an old Terraform version, or an emergency where you need it fixed *now*. Then: back up first, `plan` right after, and write down what you did.

### The workflow for a CLI rename

```bash
# 1. change the code: rename the resource, fix references
terraform plan                                  # shows destroy + create: STOP, don't apply
terraform state mv random_pet.scribe random_pet.chronicler
terraform plan                                  # "No changes." ✓
```

The order matters less than the rule: **never apply while the plan shows a destroy you didn't want.**

<div class="compare">

🦀 **Rust:** the `moved` block is a reviewed refactor in a PR; `terraform state mv` is opening the binary with a hex editor. Both can produce the same result. Only one of them is reproducible.
🔴 **Terraform:** blocks are configuration and apply everywhere; state commands touch one state file, once, unreviewed.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **State commands with a remote backend** change the shared state for everyone, right now. Make sure nobody is applying at the same time (the backend's lock helps).
- **`state rm` is not undo-able by `apply`**: the object still exists, untracked. Re-adopting it takes an `import`.
- **Typos create nothing**, but a `state mv` to a wrong address leaves the plan wanting to destroy it *and* create the right one. `plan` after every command.
- **Quote bracketed addresses** in the shell: `terraform state mv 'local_file.d[0]' 'local_file.d["a"]'`.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/02_memory_of_the_planet/08_hands_on_the_memory`

Cast the ritual. Rename the scribe to `chronicler` and move its memory with `terraform state mv`; delete the draft's block and forget it with `terraform state rm`, leaving `out/draft.txt` on disk. No `moved`/`removed` blocks this time. The Oracle checks the state, the file, and that the chronicler is the *same* pet as the old scribe (by reading the state backups).

</div>

## 📜 The Grimoire

<div class="grimoire">

- `terraform state mv OLD NEW` · `terraform state rm ADDR`
- `terraform import ADDR ID` · `terraform state pull > backup.tfstate`
- always: change code → `plan` → state command → `plan` shows "No changes."
- prefer `moved` / `removed` / `import` blocks for anything that should be reviewed

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the rename</summary>

In `main.tf`, `random_pet.scribe` appears twice: its declaration and the reference in the chronicle. Rename both, then `terraform state mv random_pet.scribe random_pet.chronicler`.

</details>
<details class="hint"><summary>Hint 2 — the draft</summary>

Delete the `local_file.draft` block. `terraform plan` now wants to destroy it. Don't apply: `terraform state rm local_file.draft`, then plan again.

</details>
<details class="hint"><summary>Hint 3 — "not the old scribe"</summary>

You applied after renaming, so the old pet was destroyed and a new one created. Start over: `terraform destroy`, `rm terraform.tfstate*`, `git checkout main.tf`, `terraform apply`, and this time move the memory *before* applying.

</details>
