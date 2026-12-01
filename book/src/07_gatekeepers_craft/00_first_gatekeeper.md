# ⚔️ 7.0 — The First Gatekeeper

> *"A Gatekeeper is a question the ritual must answer correctly, every time, forever. Ask a lazy question and you get a lazy guard."*

## ⚡ The Concept

### Where tests live

`terraform test` looks for files ending in **`.tftest.hcl`** in the module folder and in its `tests/` folder (change that with `-test-directory`). Each file is a test suite. Files run one after another, in alphabetical order; each file starts with an empty, private state.

### Anatomy of a test file

```hcl
# tests/oxygen.tftest.hcl

variables {                 # file-level: every run gets these inputs
  crew_size = 4
  days      = 10
}

run "supplies_for_four" {   # one test, with a name
  command = plan            # plan or apply (apply is the default!)

  assert {
    condition     = output.oxygen_kg == 44
    error_message = "4 colonists × 11 days should be 44 kg, got ${output.oxygen_kg}."
  }
}

run "a_big_crew" {
  command = plan

  variables {               # run-level: overrides the file-level value
    crew_size = 7
  }

  assert {
    condition     = output.habitat == "large"
    error_message = "7 colonists need a large habitat."
  }
}
```

- A **`run`** block makes the Engine plan (or apply) the module under test, with the given variables, and then checks every **`assert`**.
- **`condition`** can use anything in the module's scope: `output.x`, `var.x`, `local_file.log.content`, `data.x.y`, `module.child.out` — plus the outputs of earlier runs (next quest).
- **`error_message`** is what a reader sees when it fails. Make it teach: say what was expected, show what came out.
- **`command = plan`** checks the plan only. Nothing is created, it's fast, and it's enough whenever the values you assert are known before apply (more in 7.3).
- Variables are resolved like in a real run: file `variables {}`, then run `variables {}`, then the module's defaults. `terraform.tfvars` and `*.auto.tfvars` in the folder are loaded too.

When an assert fails, the Engine even shows you a diff:

```
Error: Test assertion failed
  │ Diff:
  │ --- actual
  │ +++ expected
  │ - 40
  │ + 44
```

### Choosing what to test

A test is only as good as the bugs it can catch. Three habits:

1. **Work out expected values by hand.** `condition = output.oxygen_kg == var.crew_size * (var.days + 1)` just repeats the formula. If the formula is wrong, the test is wrong in exactly the same way. Write `== 44`.
2. **Don't only test the defaults.** A ritual that ignores an input entirely passes every test that uses the default value.
3. **Test the edges.** If six colonists fit, test six *and* seven. Bugs live at `<` vs `<=`.

<div class="compare">

🦀 **Rust:** `#[test] fn supplies_for_four() { assert_eq!(oxygen_kg(4, 10), 44, "…"); }` — and `cargo mutants` to see if your tests would notice a bug.
🔴 **Terraform:** `run "supplies_for_four" { assert { condition = output.oxygen_kg == 44 … } }` — and in this chapter, the Oracle plays `cargo mutants`.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **`command` defaults to `apply`.** Forget it and your "quick" test really creates everything (and destroys it after).
- **An empty test file passes.** `0 passed, 0 failed` is a success to the Engine. That's why the Oracle counts your runs.
- **A condition must refer to something.** `condition = true` is rejected by `terraform validate`: it would test nothing.
- **Tests run against the folder's `terraform.tfvars` too.** Values a test doesn't set may silently come from there.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/07_gatekeepers_craft/00_first_gatekeeper`

`main.tf` is correct: don't change it. Write `tests/oxygen.tftest.hcl` following its TODOs, with at least 3 runs. The Gatekeepers gate (your tests on the true ritual) must pass, and the Oracle then lets loose four mutants on them.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `tests/*.tftest.hcl` · `terraform test`
- `variables { … }` at file level and inside a `run`
- `run "name" { command = plan|apply  assert { condition = …  error_message = "…" } }`
- In conditions: `output.x`, `var.x`, `<type>.<name>.<attr>`, `module.m.out`
- Expected values by hand · vary the inputs · test both sides of every edge

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the numbers</summary>

With 4 colonists and 10 days: oxygen is 4 × (10 + 1), water is 4 × 10 × 3. Compute them yourself and write the numbers in the asserts.

</details>
<details class="hint"><summary>Hint 2 — the habitat edge</summary>

`<= 6` means 6 is still small and 7 is large. Two runs, each with a run-level `variables { crew_size = … }`.

</details>
<details class="hint"><summary>Hint 3 — shape of a run</summary>

```hcl
run "a_full_small_habitat" {
  command = plan

  variables {
    crew_size = 6
  }

  assert {
    condition     = output.habitat == "…"
    error_message = "…"
  }
}
```

</details>
