# 🌗 Chapter 6 — Many Worlds

> *"The Order never casts a new ritual on the colony where people breathe. First it builds a test colony on the far side of the crater — same ritual, same rune, different memory. If the test dome cracks, nobody dies. Then, and only then, the real one."*

So far every ritual lived alone in its folder, with one set of answers and one `terraform.tfstate`. Real work is never like that. You read things you don't own (a machine image, a network another team runs). The same code is cast into **dev** and **prod** with different sizes and protections. State lives in a shared, locked bucket instead of on your laptop. And one stack reads another stack's outputs.

This chapter is the plumbing of professional Terraform: **data sources**, **tfvars files** and variable precedence, **backends**, **workspaces** and **remote state**. Several quests are command-line quests: the Oracle (`check.sh`) looks at what you did, not only at what you wrote.

| Quest | Topic |
|---|---|
| 6.0 | [Reading the Sky — data sources](00_reading_the_sky.md) |
| 6.1 | [Scrolls of Answers — `terraform.tfvars` & `*.auto.tfvars`](01_scrolls_of_answers.md) |
| 6.2 | [The Council of Voices — precedence, `-var-file`, `TF_VAR_`, `output -json`](02_council_of_voices.md) |
| 6.3 | [Where Memory Lives — backends & `-migrate-state`](03_where_memory_lives.md) |
| 6.4 | [Two Memories — partial backend configuration & `-reconfigure`](04_two_memories.md) |
| 6.5 | [Many Worlds — workspaces](05_many_worlds.md) |
| 6.6 | [Voices from Orbit — `terraform_remote_state`](06_voices_from_orbit.md) |
| 🏗️ | [Project: Dev & Prod Colonies](07_project_dev_prod_colonies.md) |
