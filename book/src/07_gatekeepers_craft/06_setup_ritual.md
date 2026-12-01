# ⚔️ 7.6 — The Setup Ritual

> *"Before the Gatekeeper can judge the builder, someone must scout the land. In a test, that someone is you."*

## ⚡ The Concept

Many real modules need something to **already exist**: a network to attach to, a DNS zone, a bucket, a file written by another team. Usually the module looks it up with a **data source**. In a test, nothing exists yet. You create it first — with a **helper module**, run as the first step of the test.

### A helper module

Any folder with `.tf` files is a module. Put test-only helpers under `tests/`, so they're clearly not part of the real ritual:

```
quest/
├── main.tf                  ← the ritual under test
└── tests/
    ├── setup/
    │   └── main.tf          ← creates what the ritual expects to find
    └── survey.tftest.hcl
```

```hcl
# tests/setup/main.tf
variable "sites" { type = list(object({ … })) }

resource "local_file" "survey" {
  filename = "${path.module}/out/survey.json"
  content  = jsonencode({ sites = var.sites })
}

output "path" {
  value = local_file.survey.filename
}
```

### Running it, then using it

```hcl
run "scout" {
  module {
    source = "./tests/setup"
  }

  variables {
    sites = [ … ]
  }
}

run "choose" {
  command = plan

  variables {
    survey_path = run.scout.path     # hand over what setup made
  }

  assert { … }
}
```

Everything you saw before comes together: the `module` block runs the helper instead of the root (7.5), it is *applied* (the default command) so the file really exists, and `run.scout.path` passes its output on (7.1). The root's data source then reads the real file during the plan.

At the end of the file the Engine destroys everything **in reverse order**: first what the root runs created, then the setup's file. Just like a fixture's teardown.

<div class="compare">

🦀 **Rust:** a fixture: `let dir = tempfile::tempdir()?; fs::write(dir.path().join("survey.json"), …)?;` before the code under test, cleaned up on `Drop`.
🔴 **Terraform:** a setup module in `tests/setup`, applied in the first run; its outputs flow into later runs; `terraform test` destroys it at the end.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **The setup must be applied.** `command = plan` on the setup run creates nothing: there would be no file to read.
- **Choose your fixture data like your test cases.** The survey you write decides which bugs you can catch: put a site exactly at the limit, and make the wettest site an unsafe one.
- **"Module not installed"?** `terraform init` also registers modules used by tests. Added a `module {}` block? Run init again (the quest runner always does).

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/07_gatekeepers_craft/06_setup_ritual`

Write the helper module `tests/setup/main.tf` that writes a survey file, and `tests/survey.tftest.hcl` that runs it and then tests the ritual's choices — at least four runs. Four mutants: a wrong edge, the driest site winning, unsafe sites counted, and a crash when nothing is safe.

</div>

## 📜 The Grimoire

<div class="grimoire">

- Helper modules: `tests/<name>/main.tf`
- `run "setup" { module { source = "./tests/setup" } }` — applied, outputs available
- `variables { x = run.setup.<output> }` in later runs
- Teardown: everything destroyed in reverse order at the end of the file

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the helper</summary>

It needs a `terraform` block with `local`, a `sites` variable (list of objects with name, water, radiation), a `local_file` writing `jsonencode({ sites = var.sites })`, and an output `path`.

</details>
<details class="hint"><summary>Hint 2 — a survey that catches bugs</summary>

Four sites with `max_radiation = 5`: one safe with some water, one *unsafe* with the most water of all (radiation 8), one at exactly radiation 5 with the most water among the safe ones, and one safe and dry. Then the right answer is unique, and every mutant gives a different one.

</details>
<details class="hint"><summary>Hint 3 — nobody's safe</summary>

The same `survey_path = run.scout.path`, plus `max_radiation = 0`. Expect `best_site == "none"` and `safe_sites == []`.

</details>
