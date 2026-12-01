# ⚔️ 7.4 — Mock Familiars

> *"The satellite is a week's flight away and the thermometer reads whatever the wind wants. A Gatekeeper cannot wait for either. So it conjures familiars that look exactly like them — and say exactly what it tells them to."*

## ⚡ The Concept

Real providers make tests slow, flaky, or impossible: the satellite file doesn't exist on a test machine, a random number is different every run, and at work every apply would create real cloud resources (and bills). Terraform 1.7+ lets a test replace them.

### `mock_provider` — a fake provider

```hcl
mock_provider "local" {}
```

From now on, every run in this file uses a fake `local` provider. It never reads or writes a file. It answers every plan and apply itself:

- arguments you wrote in the config are kept (`filename`, `content`);
- **computed** attributes (the ones a real provider would fill in) get made-up values: random strings, `0`, `false`, empty collections;
- data sources return made-up values too, so a missing file is no problem.

Made-up values are useless for asserts, so you can set the defaults per type:

```hcl
mock_provider "local" {
  mock_data "local_file" {
    defaults = {
      content = "clear\n"
    }
  }
  # mock_resource "local_file" { defaults = { … } } works the same way
}
```

Want the real provider in some runs and the fake in others? Give the mock an `alias` and choose per run: `providers = { local = local.fake }`.

### Overrides — fake one object, keep the rest real

```hcl
run "minus_81" {
  override_resource {
    target = random_integer.temperature
    values = { result = -81 }
  }

  override_data {
    target = data.local_file.forecast
    values = { content = "storm\n" }
  }
  …
}
```

An override replaces the *computed* values of exactly one resource, data source (`override_data`) or module (`override_module`, next quest). It works with real and mocked providers, at file level (all runs) or inside one run.

### Overrides and plans

Overridden and mocked values of **resources** only appear during **apply**: in a `command = plan` run they're still `(known after apply)`. Since Terraform 1.11 you can ask for them during the plan (that's why this quest's ritual says `required_version = ">= 1.11"`):

```hcl
override_resource {
  target          = random_integer.temperature
  override_during = plan
  values          = { result = -81 }
}
```

`override_during = plan` also works on a whole `mock_provider`. Data sources are read during the plan anyway, so their overrides are visible there already.

<div class="compare">

🦀 **Rust:** a `trait Thermometer`, and in tests a `struct FakeThermometer(i32)` (or `mockall`'s `MockThermometer::new().expect_read().return_const(-81)`).
🔴 **Terraform:** no trait needed — the Engine swaps the provider itself: `mock_provider` fakes all of it, `override_resource` fakes one object.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Overrides only shape what's created.** Runs share state (7.1): once `random_integer.temperature` exists from an earlier *apply* run, a later run's override doesn't change it — nothing is re-created. Use `command = plan` runs (they don't change the state), or give each run its own state with `state_key = "…"` (1.11+).
- **Mocked values are unknown in plan runs** unless you add `override_during = plan`.
- **`override_during = plan` + an apply run** can give *"Provider produced inconsistent final plan"*: computed attributes you didn't give a value are invented twice (once at plan, once at apply) and differ. Give every computed attribute of that type a default, or keep plan-time overrides in plan runs.
- **Mocks prove your logic, not the provider.** A mock happily accepts arguments the real API would reject. Keep at least one real integration test somewhere.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/07_gatekeepers_craft/04_mock_familiars`

The weather ritual reads `satellite/forecast.txt` (which doesn't exist) and a random thermometer. Write `tests/weather.tftest.hcl`: at least five runs, a `mock_provider`, an `override_resource` and an `override_data` (or `mock_data`). Cover every order, the -80 °C edge, and what happens when a storm and the cold come together.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `mock_provider "p" { mock_resource "t" { defaults = {…} }  mock_data "t" { defaults = {…} } }`
- `mock_provider "p" { alias = "fake" }` + `providers = { p = p.fake }` in a run
- `override_resource { target = addr  values = {…} }` · `override_data { … }` · `override_module { target  outputs }`
- `override_during = plan` (1.11+) — visible in plan runs
- `state_key = "x"` (1.11+) — a run with its own state

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the satellite</summary>

The real forecast is `"storm\n"`, with a newline. Fake it exactly like that: the ritual trims it, and a test that fakes `"storm"` without the newline can't tell a ritual that trims from one that doesn't.

</details>
<details class="hint"><summary>Hint 2 — the thermometer, run by run</summary>

Use plan runs with a run-level `override_resource` on `random_integer.temperature` and `override_during = plan`. Plan runs don't change the shared state, so each run starts fresh. Your edge runs: -80 (not yet colder than -80) and -81.

</details>
<details class="hint"><summary>Hint 3 — the mock</summary>

```hcl
mock_provider "local" {
  override_during = plan

  mock_data "local_file" {
    defaults = {
      content = "…"
    }
  }
}
```

A run with a storm then adds its own `override_data` on `data.local_file.forecast`.

</details>
