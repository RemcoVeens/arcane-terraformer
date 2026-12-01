# ⚔️ 1.4 — Scry, Cast, Unmake

> *"The careless mage casts and then looks. The Terraformer looks, then casts exactly what was seen."*

## ⚡ The Concept

Four commands are the heartbeat of all Terraform work:

| Command | Ritual | What it does |
|---|---|---|
| `terraform init` | summon | download providers & modules, set up the backend. Run once per folder (and after adding providers/modules). |
| `terraform plan` | scry | compare **configuration** with **state** (and reality) → a list of actions: `+` create, `~` update in place, `-/+` replace, `-` destroy. Changes nothing. |
| `terraform apply` | cast | make a plan, ask "yes?", then execute it and record the result in **state**. |
| `terraform destroy` | unmake | plan the destruction of everything in state, ask, execute. |

### State: the memory of the planet

After `apply`, a file `terraform.tfstate` appears. It's JSON: every resource Terraform created, with its ID and all attributes. Next time you plan, the Engine compares your config with this memory. That's how it knows the file *already exists* and needn't be created again. Chapter 2 is all about state.

```bash
terraform state list                    # every address the planet remembers
terraform state show local_file.flag    # one resource in detail
terraform show                          # everything, human readable
```

### Saved plans

In a team or a CI pipeline you never want "apply whatever it is *now*". You want "apply exactly what was reviewed":

```bash
terraform plan -out=landing.tfplan      # scry and seal the vision
terraform show landing.tfplan           # anyone can review it
terraform apply landing.tfplan          # cast exactly that, no questions asked
```

If the world changed between plan and apply, applying a saved plan fails with "Saved plan is stale" instead of doing something unreviewed.

### Drift

Delete `out/flag.txt` by hand and run `terraform plan`. The Engine *refreshes* (re-reads every resource) and notices reality no longer matches its memory: it plans to create the file again. Terraform constantly pulls reality back to the configuration.

<div class="compare">

🦀 **Rust:** `cargo check` (look) → `cargo build` (do) — and build is idempotent: nothing changed, nothing rebuilt.
🔴 **Terraform:** `plan` (look) → `apply` (do). Same idempotence: apply twice and the second says *"No changes. Your infrastructure matches the configuration."*

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Never edit `terraform.tfstate` by hand.** Never delete it either: the Engine would forget everything it made, and try to create it all again.
- **`-auto-approve`** skips the question. Fine for scripts and tests, dangerous for your fingers.
- **Random values are stable.** `random_pet` picks a name *once*, at create time, and remembers it in state. Plan again — same name. Destroy and apply — new name.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/01_landfall/04_scry_cast_unmake`

The ritual is complete. Go into the folder and run the loop yourself: `init`, `plan`, `plan -out=landing.tfplan`, `apply landing.tfplan`, `state list`, `show`. The Oracle (`check.sh`) checks that the plan was saved, the planet remembers both resources, and a new plan shows no changes.

Bonus (after it passes): delete `out/flag.txt`, plan, apply. Then `terraform destroy`, and `apply` again — notice the new expedition name.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `terraform init` → `plan` → `apply` → `destroy`
- `plan -out=f.tfplan` · `show f.tfplan` · `apply f.tfplan`
- `state list` · `state show ADDR` · `show`
- `+` create · `~` update · `-/+` replace · `-` destroy
- `plan -detailed-exitcode` → exit 0 = no changes, 2 = changes (great for scripts)

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1</summary>

`cd quests/01_landfall/04_scry_cast_unmake`, then type the commands in the comment at the top of `main.tf`, in order.

</details>
<details class="hint"><summary>Hint 2 — "Saved plan is stale"</summary>

You applied something else after saving the plan. Just make a new one: `terraform plan -out=landing.tfplan`, then apply it.

</details>
