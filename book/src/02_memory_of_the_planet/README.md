# 🧠 Chapter 2 — Memory of the Planet

> *"The colony grows: domes, drills, a reactor, a registry of habitats. Every recast, the Engine asks the same question — what did I make last time? The answer is not in your ritual. It is in the Memory of the Planet. Whatever the memory loses, the Engine destroys or forgets."*

Chapter 1 taught you to *declare* things. This chapter is about what happens **after**: the state file that links every resource in your configuration to a real object, and how to change your configuration without the Engine tearing down what already stands. That's most of real Terraform work: not writing the first version, but changing the tenth one safely.

You'll read the state, control when random values are regenerated, steer the dependency graph, put `lifecycle` wards on resources, force a replacement on purpose, and refactor: rename, forget and adopt resources with `moved`, `removed` and `import` blocks, and with the `terraform state` commands when blocks won't do.

| Quest | Topic |
|---|---|
| 2.0 | [What the Planet Remembers — the state file](00_what_the_planet_remembers.md) |
| 2.1 | [Stable and Fickle — `random_*` keepers & `terraform_data`](01_stable_and_fickle.md) |
| 2.2 | [Threads of Fate — addresses & dependencies](02_threads_of_fate.md) |
| 2.3 | [Wards — `ignore_changes` & `replace_triggered_by`](03_wards.md) |
| 2.4 | [The Unbroken Shelter — `create_before_destroy`](04_unbroken_shelter.md) |
| 2.5 | [Recast — `apply -replace` & `prevent_destroy`](05_recast.md) |
| 2.6 | [New Names — `moved` blocks](06_new_names.md) |
| 2.7 | [Forget and Adopt — `removed` & `import` blocks](07_forget_and_adopt.md) |
| 2.8 | [Hands on the Memory — `terraform state mv / rm`](08_hands_on_the_memory.md) |
| 🏗️ | [Project: The Habitat Registry](09_project_habitat_registry.md) |

Several quests in this chapter are judged by an Oracle (`check.sh`) that needs **`jq`** (`sudo apt install jq`). Three of them cast a `legacy/` ritual into a scratch planet and scry *your* ritual against its memory: that's how a reviewer checks a refactor in real life.
