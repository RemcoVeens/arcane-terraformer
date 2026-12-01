# 🛡️ Chapter 7 — The Gatekeepers' Craft

> *"The Council summons you. 'Six chapters long the Gatekeepers judged your rituals. Now the colonies multiply faster than the Order can watch them. From today, you forge the Gatekeepers — and yours had better be harder to fool than ours were.'"*

Until now every quest came with its tests. In this chapter **you write them**. You learn the anatomy of a `.tftest.hcl` file, how runs share state, how to prove a guard *refuses* bad input, how to replace providers and modules with mocks so a test runs in a blink without touching the world, how to test a child module on its own, and how to wire it all into a CI pipeline.

### How these quests are judged: mutants

A test that passes proves little. A test that passes on the correct ritual **and fails on a broken one** proves something. So in most quests of this chapter the ritual is correct and you don't touch it. The Oracle (`check.sh`) keeps a few **mutants** — copies of the ritual with one small, realistic bug each (an off-by-one, a `<` that should be `<=`, a forgotten validation). It runs *your* tests against each mutant, and every mutant must make your tests fail:

```
  ☠ mutant reserve_day_forgotten caught
✗ Mutant "habitat_boundary" survived: a crew of exactly 6 gets a "large" habitat (< instead of <=). Test the edge!
```

This is **mutation testing** — the same idea as `cargo mutants` in Rust. The mutants live in a hidden `.mutants/` folder in each quest. You *can* peek, but try to write tests good enough that you don't need to.

| Quest | Topic |
|---|---|
| 7.0 | [The First Gatekeeper — anatomy of a test file](00_first_gatekeeper.md) |
| 7.1 | [Many Runs, One Memory — run order, shared state, `run.<name>`](01_shared_memory.md) |
| 7.2 | [Welcome Failures — `expect_failures`](02_expected_failures.md) |
| 7.3 | [What the Scrying Cannot See — plan vs apply tests](03_plan_or_apply.md) |
| 7.4 | [Mock Familiars — `mock_provider` and overrides](04_mock_familiars.md) |
| 7.5 | [The Sigil Under Glass — testing modules, `override_module`](05_sigil_under_glass.md) |
| 7.6 | [The Setup Ritual — helper modules in tests](06_setup_ritual.md) |
| 7.7 | [The Watchtower — `-filter`, `-verbose`, validate and CI](07_watchtower.md) |
| 🏗️ | [Project: A Tested Sigil](08_project_tested_sigil.md) |

<div class="pitfall">

⚠️ Some features in this chapter need a recent Terraform: mocks and overrides need **1.7**, `override_during` and `state_key` need **1.11**. Check `terraform version`.

</div>
