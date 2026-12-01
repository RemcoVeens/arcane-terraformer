# ✳️ Chapter 4 — The Multiplying Sigil

> *"One dome is a shelter. It is not a colony. The Order does not need a mage who can raise a dome — it needs a mage who can write one sigil and watch a district rise."*

Until now, every resource block made exactly one thing. Real infrastructure comes in *fleets*: a subnet per availability zone, a bucket per team, a DNS record per service, a user per entry of a CSV. In this chapter you learn to multiply: `count` and `for_each`, how to feed them, why `for_each` is almost always the better choice, and how to unfold nested blocks with `dynamic`.

Then you learn to *guard* what you multiply. When one sigil raises fifty things, a bad input breaks fifty things. Variable validation, preconditions, postconditions and `check` blocks let a ritual refuse nonsense early — with a message a human can act on.

| Quest | Topic |
|---|---|
| 4.0 | [Many Hands — `count`](00_many_hands.md) |
| 4.1 | [The Maybe-Sigil — conditional resources](01_maybe_sigil.md) |
| 4.2 | [Domes with Names — `for_each` over maps and sets](02_named_domes.md) |
| 4.3 | [The Shifting Count — why `for_each` beats `count`, and `moved`](03_shifting_count.md) |
| 4.4 | [From Lists to Maps — feeding `for_each`](04_lists_to_maps.md) |
| 4.5 | [Chained Sigils — `for_each` over another resource](05_chained_sigils.md) |
| 4.6 | [Unfolding Blocks — `dynamic` blocks](06_unfolding_blocks.md) |
| 4.7 | [Wards on the Gate — validation, `sensitive`, `nullable`](07_wards.md) |
| 4.8 | [Oaths and Omens — pre/postconditions and `check` blocks](08_oaths_and_omens.md) |
| 🏗️ | [Project: The Dome District](09_project_dome_district.md) |
