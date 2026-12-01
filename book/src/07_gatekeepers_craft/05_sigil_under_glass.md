# ⚔️ 7.5 — The Sigil Under Glass

> *"A sigil is tested twice: alone, under glass, where every line of it can be seen — and in the ritual that wears it, where only its shape matters."*

## ⚡ The Concept

Chapter 5 taught you to build modules. A module that other colonies use needs its own Gatekeepers — and the root ritual that uses it should be testable without dragging the whole module along.

### Testing a child module directly

A run can test **another module instead of the root**:

```hcl
run "the_sigil_alone" {
  module {
    source = "./modules/airlock"
  }

  variables {           # the MODULE's variables now
    gate = "east"
    crew = ["sana", "noor", "sana"]
  }

  assert {
    condition     = length(output.code) == 8   # the MODULE's outputs
    error_message = "…"
  }
}
```

Inside this run, `var.*`, `output.*` and resource addresses all refer to the module under glass. `expect_failures = [var.gate]` tests the module's own validations. The source can be a local path or a registry module (`source = "hashicorp/…"`, `version = "…"`); `terraform init` installs modules used by tests too.

Each module under test has its **own state** in the test file, so runs on the module and runs on the root don't disturb each other.

### Faking a module: `override_module`

When you test the root, you may not want the real module: it may be slow, need credentials, or be random. Replace its outputs:

```hcl
run "the_roster" {
  override_module {
    target = module.north
    outputs = {
      code   = "abcd1234"
      badges = ["ilya may pass north"]
    }
  }

  assert {
    condition     = output.roster == "ilya may pass north\nCode: abcd1234\n"
    error_message = "…"
  }
}
```

Nothing inside `module.north` is planned or created: it simply "returns" those outputs. Now the root's own logic (here: how it joins badges into a file) is tested with exact, known values.

<div class="compare">

🦀 **Rust:** unit tests inside the module (`#[cfg(test)] mod tests`) for the module itself; the caller tested with a fake that implements the module's trait.
🔴 **Terraform:** `module { source = "./modules/airlock" }` in a run for the module itself; `override_module` to fake it while testing the caller.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Lists vs tuples.** `[for c in var.crew : …]` makes a *tuple*, `sort(…)` and a `list(string)` variable make a *list*. `output.badges == ["a", "b"]` is `false` when the output is a list, even with the same elements! Compare with `tolist([...])`, or compare `jsonencode()`d values.
- **Override outputs must fit their use.** If the root does `length(module.north.badges)`, the fake `badges` must be a collection.
- **Newlines count.** `"a\nb"` and `"a\nb\n"` are different files. Test the exact text.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/07_gatekeepers_craft/05_sigil_under_glass`

Write `tests/airlock.tftest.hcl`: test `modules/airlock` under glass (its code, its badges, its validation), and test the root's roster with `override_module`. At least four runs. Three mutants hide in the module, one in the root.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `run "x" { module { source = "./modules/m" } … }` — test that module instead of the root
- `override_module { target = module.m  outputs = { … } }`
- Each module under test has its own state per test file
- `tolist([...])` when comparing against a list-typed output

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the module alone</summary>

The code is random, so use `command = apply` and check its shape: `can(regex("^[a-z0-9]{8}$", output.code))`. The badges are deterministic: with crew `["sana", "noor", "sana"]` and gate `east` you know the exact (sorted, de-duplicated) list.

</details>
<details class="hint"><summary>Hint 2 — the bad gate name</summary>

Same `module { source = … }` block, `gate = "North"`, a crew, and `expect_failures = [var.gate]`.

</details>
<details class="hint"><summary>Hint 3 — the roster</summary>

No `module` block: that's the root. `override_module` with `target = module.north`, two badges and a code you choose. The roster is the badges joined with `\n`, then `\nCode: <code>\n`.

</details>
