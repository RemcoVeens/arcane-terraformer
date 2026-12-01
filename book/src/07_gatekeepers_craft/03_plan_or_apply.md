# ⚔️ 7.3 — What the Scrying Cannot See

> *"The scrying shows the shape of what will be. Not its face. The face only exists once it is cast."*

## ⚡ The Concept

### What a plan knows

A `command = plan` run sees exactly what `terraform plan` would show you:

- **known:** variables, locals built from them, arguments you wrote in the config (`local_file.beacon.filename`), and everything already in the run's state from an earlier apply;
- **unknown** — `(known after apply)`: attributes the provider computes when it creates the object (`random_id.beacon.hex`, `local_file.x.id`, a cloud resource's ARN), and everything built from them. One unknown ingredient makes the whole string unknown: `"OLYMPUS-${random_id.beacon.hex}"` is unknown, even its prefix.

Assert on an unknown value in a plan run and the Engine stops with:

```
Error: Unknown condition value
  Condition expression could not be evaluated at this time. This means you have
  executed a `run` block with `command = plan` and one of the values your
  condition depended on is not known until after the plan has been applied.
```

### Which command, then?

| `command = plan` | `command = apply` |
|---|---|
| fast, creates nothing | really creates (and later destroys) everything |
| logic on inputs: names, counts, maps, conditions, validations | values computed by providers, real side effects |
| "unit test" | "integration test" |

A good suite uses **plan wherever it can** and apply where it must. You can also mix: an apply run first, then plan runs that check how a *change* would be planned against the state it left — in those, the earlier values are known.

`-verbose` prints the plan (or state) of every run, so you can see what's known and what isn't:

```bash
terraform test -verbose
```

<div class="compare">

🦀 **Rust:** a unit test calls a pure function; an integration test spins up the real database. Same split, same trade-off: speed vs. realism.
🔴 **Terraform:** `command = plan` tests the ritual's logic; `command = apply` tests what the providers really produce.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **`can()` doesn't save you.** `can(regex("…", unknown))` is itself unknown, not `false`.
- **Don't switch everything to apply** just to make the error go away. Your suite becomes slow, and against a real cloud, expensive.
- **A plan after an apply** sees the remembered values. A plan *before* any apply sees none.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/07_gatekeepers_craft/03_plan_or_apply`

This time the tests exist, and they're broken: `tests/beacon.tftest.hcl` asks plans about things only an apply can know. Fix the file. Keep every assert (move them if you must), keep the run names, and keep at least two runs as `command = plan`. The Oracle then checks your fixed tests still catch four mutants.

</div>

## 📜 The Grimoire

<div class="grimoire">

- Plan knows: inputs, config arguments, state from earlier applies
- Plan doesn't know: provider-computed attributes and anything built from them
- "Unknown condition value" → move the assert to an apply run (or see 7.4: overrides)
- `terraform test -verbose` — show each run's plan/state

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — which asserts are the problem?</summary>

Run `just quest` and read which line the error points at. The frequency and the file path come from variables only. The callsign and the beacon text contain `random_id.beacon.hex`.

</details>
<details class="hint"><summary>Hint 2 — where to move them</summary>

"tuning" can stay a plan if the callsign assert moves out. "the_beacon_speaks" needs the real callsign: make it the apply. Then "retune" runs *after* an apply…

</details>
<details class="hint"><summary>Hint 3 — and retune?</summary>

After `the_beacon_speaks` has applied, the beacon's random id lives in the shared state. A plan with `band = 5` keeps it — so the callsign is known, and `retune` can stay `command = plan`.

</details>
