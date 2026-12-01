# ⚗️ How to Play

## 1. The tools

```bash
terraform version     # you need 1.11 or newer (some Gatekeepers use newer test features)
docker version        # only needed for chapter 8
jq --version          # some Oracles (check.sh) read Terraform's JSON with it
just --version        # already installed for Arcane Rust
mdbook --version      # ditto
```

No Terraform yet? Either add HashiCorp's apt repository and `sudo apt install terraform`, or download the zip from <https://developer.hashicorp.com/terraform/install>, check its SHA256 and put the `terraform` binary in `~/.local/bin`.

Use an editor with the **Terraform language server** (`terraform-ls`; Zed's Terraform extension installs it) — it shows errors as you type and completes resource arguments.

Providers are downloaded **once** into `~/.terraform.d/plugin-cache` and shared by every quest (`just quest` sets this up for you). The first quest that uses a provider needs internet; after that you can work offline. If you run `terraform init` by hand in a quest folder, export the same two variables to reuse the cache: `TF_PLUGIN_CACHE_DIR=~/.terraform.d/plugin-cache` and `TF_PLUGIN_CACHE_MAY_BREAK_DEPENDENCY_LOCK_FILE=true` (put them in your shell profile).

## 2. The loop

From the root of the repository:

```bash
just book     # open this book in your browser
just quest    # check your current quest, open the next one when it passes
just edit     # open the current quest in Zed
just watch    # re-check every time you save
just rank     # see your XP and terraformer rank
```

`just quest` works through `quests/` in order. For every quest it runs five gates and stops at the first one that fails:

1. **fmt** — `terraform fmt -check`: the glyphs must be in canonical order. Fix with `terraform fmt -recursive`.
2. **init** — `terraform init`: summon the providers the ritual needs.
3. **validate** — `terraform validate`: the ritual must make sense (syntax, types, references).
4. **test** — `terraform test`: every Gatekeeper in `tests/*.tftest.hcl` must pass.
5. **check** — only in some quests: a `check.sh` that inspects what *you* did on the command line (for example: is there a state file, did you save a plan).

When all gates are green the quest is recorded in `quests/progress.txt` and the runner tells you which quest is next.

Other spells: `just quest 2 3` checks quest 2.3 directly, `just recheck` re-checks everything you've solved.

## 3. A quest, step by step

1. Read the page in this book.
2. Open the quest folder named in the ⚔️ **Quest** box (`just edit`).
3. Read `main.tf` from top to bottom — the comments tell you what to do. The `tests/` folder is the exact spec: read it too, it's plain HCL.
4. Fill in the `TODO`s.
5. `just quest`. Red? Read the message — **errors are your teachers**. Green? Onward!

Inside a quest folder you can run any `terraform` command yourself — and you should. `terraform plan` shows what the Engine *would* do; `terraform console` lets you try expressions.

Stuck? Every page ends with progressive 🔮 **Hints**. Open them one at a time.

<div class="pitfall">

⚠️ **Don't edit the tests.** They are the Gatekeepers. Bribing them only cheats yourself.

</div>

## 4. Where do things go?

Rituals that conjure files write them into an `out/` folder inside the quest. Tests clean up after themselves (`terraform test` destroys everything it created). State files (`terraform.tfstate`) only appear when *you* run `terraform apply` yourself. All of these are git-ignored.

<div class="pitfall">

⚠️ **The Gatekeepers tidy up — including your files.** If you `terraform apply` a quest yourself and then run `just quest`, the test's cleanup deletes the files in `out/` (they have the same paths). Your own state still remembers them, so your next `terraform plan` wants to create them again. That's not a bug in your ritual — it's drift (quest 1.4). Just apply again, or `terraform destroy` before running `just quest`.

In **chapter 8** this matters more: container names and ports are global on your Docker host. A container you applied by hand and forgot to destroy makes the Gatekeepers fail with *"container name already in use"*. `terraform destroy` in that quest folder fixes it.

</div>

## 5. Projects

The last quest of every chapter is a **Project**: a bigger ritual that you can cast for real.

```bash
just play 1     # terraform apply in the chapter-1 project, then show what it made
just unplay 1   # terraform destroy it again
```

## 6. Ranks

| Progress | Rank |
|---|---|
| start | 🕯️ Dust Apprentice |
| 15 % | 🌱 Seed Initiate |
| 30 % | 💧 Water Adept |
| 50 % | 🌬️ Atmosphere Conjurer |
| 75 % | 🔥 Core Sorcerer |
| 100 % | 🌍 Worldshaper — every quest complete |

A quest is worth **10 XP**, a project **50 XP**.
