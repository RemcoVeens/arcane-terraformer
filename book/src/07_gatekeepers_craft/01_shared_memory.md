# ⚔️ 7.1 — Many Runs, One Memory

> *"The second Gatekeeper does not start from nothing. It stands on the ground the first one cast — and it may ask the first what it saw."*

## ⚡ The Concept

### Runs share one state

The runs in a test file are **not** isolated like Rust tests. They run **in order, top to bottom**, and they share **one state** (per module under test):

```
run "found"   (apply)  → creates random_pet.colony + local_file.registry
run "grow"    (apply)  → plans against that state: an UPDATE, not a fresh create
run "the_last_one"     → updates again
(end of file)          → the Engine destroys everything, in reverse order
```

That makes a test file a little story: create something, then change an input, and check what the Engine does with what already exists. Exactly the situation of every real `terraform apply` after the first one, and exactly where bugs like "renames the colony on every change" hide.

A `command = plan` run does not change the shared state: it plans against whatever earlier *apply* runs left behind.

### Asking an earlier run: `run.<name>.<output>`

Every run's **outputs** stay available to later runs:

```hcl
run "found" {
  variables { settlers = 3 }
}

run "grow" {
  variables { settlers = 12 }

  assert {
    condition     = output.name == run.found.name
    error_message = "Renamed from ${run.found.name} to ${output.name}!"
  }
}
```

`run.found.name` is the `name` output as it was at the end of `found`. You can use it in asserts — and also as an input: `variables { colony = run.found.name }`.

### When a run fails

A failed **assertion** marks the run failed, but the next runs still execute. An **error** (the plan itself fails, or a condition can't be evaluated) makes the Engine skip the rest of the file: the state may be broken, so later runs couldn't be trusted.

<div class="compare">

🦀 **Rust:** every `#[test]` is isolated and may run in parallel, in any order. Shared setup needs a fixture.
🔴 **Terraform:** runs in a file are sequential steps over one shared state — closer to an integration test that walks through a scenario. (Terraform 1.11+ can give a run its own state with `state_key = "…"`, and 1.12+ can run independent runs in parallel with `parallel = true`.)

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Order matters.** Move a run up and its assertions see a different world.
- **Only outputs travel.** `run.found.name` works; `run.found.random_pet.colony.id` doesn't. Need something? Output it.
- **Unknown at plan.** A random name doesn't exist until apply. Asserting on it in a `command = plan` run that comes *before* any apply is an error (7.3 is all about this).

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/07_gatekeepers_craft/01_shared_memory`

The colony ritual is correct. Write `tests/registry.tftest.hcl` — at least three runs that walk the colony through its life, and at least one assert that compares with an earlier run. The mutants include one that gives the colony a new name whenever it grows.

</div>

## 📜 The Grimoire

<div class="grimoire">

- Runs execute in file order and share one state per module under test
- Destroy happens once, at the end of the file, in reverse order
- `run.<run name>.<output name>` — an earlier run's output, in asserts and `variables`
- Failed assert → next runs continue · error → the rest is skipped
- `state_key = "x"` (1.11+) — a separate state for that run

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the name has two words</summary>

`length(split("-", output.name)) == 2`

</details>
<details class="hint"><summary>Hint 2 — the registry text</summary>

You don't know the random name in advance, but you can build the expected text from the output: `output.registry == "Colony ${output.name}: 3 settlers\n"`. In later runs, use `run.found.name` instead: that also checks the name didn't change.

</details>
<details class="hint"><summary>Hint 3 — growing</summary>

```hcl
run "grow" {
  variables {
    settlers = 12
  }

  assert {
    condition     = output.name == run.found.name
    error_message = "…"
  }
  # and the registry…
}
```

</details>
