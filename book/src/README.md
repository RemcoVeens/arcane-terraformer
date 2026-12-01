# 🔴 Arcane Terraforming — The Red Grimoire

> *"The Order sent its mages to many worlds. To Mars it sent the ones who could write. For on Mars, nothing is conjured by gesture — only by the written ritual, read by the Engine, remembered by the planet."*

Welcome, **Terraformer**. You have arrived on a dead red world with one tool: **Terraform**, the Engine that turns written rituals into real things — and remembers every one it made.

Like *Arcane Rust*, this is not a tutorial. It is a **quest**. Every page ends with a small Terraform configuration in `quests/` with `TODO`s and a set of **Gatekeepers** (`terraform test` files). The quest runner checks your work and only opens the next door when the Gatekeepers are satisfied.

Everything runs on **your own machine**. No cloud account, no bill, no risk: the Engine conjures files, random names, timers and — in the last chapter — real Docker containers. The language, the workflow and the habits are exactly the ones you'll use at work against AWS, Azure or GCP; only the provider changes.

## 🗺️ The Road Ahead

| Chapter | Title | Concepts | Project |
|---|---|---|---|
| 1 | Landfall | HCL, providers, resources, the init/plan/apply loop, variables, outputs | The Landing Beacon |
| 2 | Memory of the Planet | state, dependencies, lifecycle, `moved`/`import`/`removed` | The Habitat Registry |
| 3 | Runes of Expression | locals, templates, collections, `for` expressions, functions | The Atmosphere Report |
| 4 | The Multiplying Sigil | `count`, `for_each`, dynamic blocks, validation, conditions | The Dome District |
| 5 | Sigils of the Order | modules: inputs, outputs, composition, refactoring | Three Settlements |
| 6 | Many Worlds | data sources, tfvars, backends, workspaces, remote state | Dev & Prod Colonies |
| 7 | The Gatekeepers' Craft | writing your own `terraform test`, mocks, overrides | A Tested Sigil |
| 8 | The Living Planet | real infrastructure with the Docker provider | The Colony Stack |

## 🧠 Before you start

You've walked the Arcane Rust path, so whenever Terraform does something that has a Rust cousin, you'll see a comparison box:

<div class="compare">

🦀 **Rust** `Cargo.toml` declares dependencies, `Cargo.lock` pins them · 🔴 **Terraform** `required_providers` declares providers, `.terraform.lock.hcl` pins them.

</div>

The biggest mindset shift: Rust code *does* things in order. A Terraform configuration *describes* the world you want. The Engine compares that description with what it remembers (**state**) and works out the steps itself.

Head to **[How to Play](how_to_play.md)** to set up your workshop.

> *"Write it down, and the planet will remember. Forget to write it down, and the planet will forget you."* — The First Terraformer
