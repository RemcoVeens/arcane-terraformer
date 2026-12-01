# 🔯 Chapter 5 — Sigils of the Order

> *"A letter arrives from the Order, sealed in red wax: 'Every colony on this world shall be built the same way. We will not inspect a hundred hand-written rituals. Carve the pattern once — as a sigil — and invoke it wherever a colony is needed.'"*

So far every ritual you wrote was a single folder. At work that stops scaling on day two: the same network, the same database, the same bucket-with-the-right-settings, copied into every project and drifting apart. Terraform's answer is the **module** — a folder of `.tf` files that you call like a function, with inputs, outputs and its own resources.

In this chapter you call modules, design them well (what is required, what has a default, what is public), wire them together, multiply them with `for_each`, learn where modules come from in real life (registry, git) and — the most valuable skill of all — move existing, *live* infrastructure into a module without destroying a single thing.

| Quest | Topic |
|---|---|
| 5.0 | [The First Sigil — root and child modules, calling a module](00_first_sigil.md) |
| 5.1 | [The Sigil Speaks — module inputs and outputs](01_sigil_speaks.md) |
| 5.2 | [A Well-Carved Sigil — required vs optional, outputs as the public API](02_well_carved_sigil.md) |
| 5.3 | [Bound Sigils — composing modules](03_bound_sigils.md) |
| 5.4 | [A Circle of Sigils — `count` and `for_each` on modules](04_many_sigils.md) |
| 5.5 | [The Sigil's Familiars — providers in child modules](05_sigil_familiars.md) |
| 5.6 | [Where Sigils Come From — sources and versions](06_sigil_origins.md) |
| 5.7 | [Recarving Without Unmaking — refactoring into a module with `moved`](07_recarving.md) |
| 🏗️ | [Project: Three Settlements](08_project_three_settlements.md) |
