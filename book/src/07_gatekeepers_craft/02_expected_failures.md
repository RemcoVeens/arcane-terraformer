# ⚔️ 7.2 — Welcome Failures

> *"A wall that has never been tested has never been a wall. Throw stones at it — and cheer when they bounce."*

## ⚡ The Concept

In Chapter 4 you wrote guards: variable `validation`, `precondition`/`postcondition`, and `check` blocks. A guard that never refuses anything is a bug, and the only way to know is a test that *throws a bad value at it* and expects the refusal.

### `expect_failures`

```hcl
run "an_overfull_dome" {
  command = plan

  variables {
    crew_size = 13
  }

  expect_failures = [var.crew_size]
}
```

This run **passes** only if `var.crew_size`'s validation fails. If the validation lets 13 through, the run fails with *"Missing expected failure"*. If something *else* fails (a different validation, a precondition), the run fails too — that's an unexpected error.

What you can list (the "checkable objects"):

| Guard | In `expect_failures` |
|---|---|
| `validation` in `variable "x"` | `var.x` |
| `precondition` / `postcondition` in a resource or data source | `terraform_data.dome`, `data.local_file.f` |
| `precondition` in an `output "x"` | `output.x` |
| `check "x"` block | `check.x` |

A `check` block never stops a real apply: it only warns. In a test, its failure is still visible, and `expect_failures = [check.radiation]` turns "it warned" into a passing run.

### Test both sides of the wall

For every guard, two runs:

- one value just **inside** the rule, which must be accepted (no `expect_failures`, maybe an assert);
- one value just **outside**, which must be refused.

Only testing the refusal misses a guard that is too strict; only testing the happy path misses a guard that is too loose.

<div class="compare">

🦀 **Rust:** `#[test] #[should_panic(expected = "1 to 12")] fn overfull() { Dome::new(13); }`
🔴 **Terraform:** `run "overfull" { variables { crew_size = 13 }  expect_failures = [var.crew_size] }`

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **One bad value at a time.** Make a run fail on exactly the guard you're testing. 13 colonists with only 2 tanks breaks two guards at once: what does the run then prove?
- **`command = plan` is your friend here.** Validations and most preconditions are checked during the plan; a run expecting a failure stops there anyway.
- **No asserts after a refusal.** When a validation or precondition refuses, there is no plan to look at: an `assert` in that same run errors with *"Unknown condition value"*. Put your assertions in separate runs. (A `check` only warns, so the plan exists and asserts still work there.)

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/07_gatekeepers_craft/02_expected_failures`

The dome ritual has four guards: two validations, a precondition and a check. Write `tests/failures.tftest.hcl` with at least six runs that prove each guard refuses what it should — and lets through what it should. Five mutants are waiting, some too loose, one too strict.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `expect_failures = [var.x]` · `[terraform_data.y]` · `[output.z]` · `[check.c]`
- "Missing expected failure" → the guard let it through
- An unexpected error → wrong value, or two guards tripping at once
- Every guard: one run just inside, one just outside

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the edges</summary>

crew_size: 12 accepted, 13 refused. But 12 colonists need 4 tanks (one tank keeps three alive), or the precondition trips instead. Shield: 20 is fine, 19 warns.

</details>
<details class="hint"><summary>Hint 2 — a name with capitals</summary>

```hcl
run "a_shouting_name" {
  command = plan

  variables {
    dome_name = "Red-Hope"
  }

  expect_failures = [var.dome_name]
}
```

</details>
<details class="hint"><summary>Hint 3 — the precondition and the check</summary>

The precondition lives in `terraform_data.dome`, so that's the address you expect to fail. Seven colonists with two tanks is one too many. The check block is `check.radiation`.

</details>
