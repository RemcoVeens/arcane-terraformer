# 🔴 Arcane Terraforming — The Red Grimoire

Learn Terraform by terraforming Mars with magic, one tested quest at a time.
8 chapters · every quest checked by `terraform test` · everything runs locally (no cloud account).

## Start

```bash
terraform version   # >= 1.11 (see book/src/how_to_play.md to install)
just book      # read the quest in your browser
just quest     # check your work, unlock the next quest
just edit      # open the current quest in Zed
just watch     # re-check on every save
just rank      # XP & terraformer rank
```

## How it works

- `book/` — the story and the concepts (mdBook). Each page ends with a ⚔️ **Quest**.
- `quests/NN_chapter/NN_quest/` — a small Terraform configuration with `TODO`s and Gatekeepers in `tests/*.tftest.hcl`.
- `scripts/quest.sh` runs fmt → init → validate → test (→ `check.sh`) and records progress in `quests/progress.txt`.
- Stuck? Each book page has progressive 🔮 hints. Don't edit the tests.
- Chapter projects can be cast for real: `just play 1` / `just unplay 1`.

Authors: `SOLUTIONS=… scripts/verify-course.sh` proves every quest fails as shipped and passes when solved. Solutions are kept outside this repo.
