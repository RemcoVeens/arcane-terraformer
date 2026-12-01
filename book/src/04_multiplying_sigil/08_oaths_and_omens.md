# ⚔️ 4.8 — Oaths and Omens

> *"An oath is sworn before the casting, or after it, and breaking it halts the ritual. An omen is only read aloud. The wise mage knows which is which."*

## ⚡ The Concept

Validation guards *inputs*. Sometimes the thing to guard is a resource: what it needs before it is built, and what must be true once it exists.

### `precondition` — an oath before

```hcl
resource "local_file" "plant" {
  # ...
  lifecycle {
    precondition {
      condition     = var.colonists <= 60
      error_message = "The plant is rated for at most 60 colonists, not ${var.colonists}."
    }
  }
}
```

Checked **before** the resource is planned. If it fails, the plan stops with your message. Use it for assumptions that involve more than one input, a data source, or another resource: "this AMI must be x86", "the subnet must be in the same region".

### `postcondition` — an oath after

```hcl
resource "random_integer" "oxygen_output" {
  # ...
  lifecycle {
    postcondition {
      condition     = self.result >= local.oxygen_need
      error_message = "The plant produces ${self.result} kg/day; the colony needs ${local.oxygen_need}."
    }
  }
}
```

Checked **after** the resource is planned *and* again after it is applied. `self` is the resource itself, including attributes only known after apply. If it fails, the apply stops there: everything that depends on this resource is not touched. Use it for guarantees other parts rely on: "the instance got a public IP", "the file isn't empty", "the district has room for everyone".

Both conditions are **errors**: they block the run. In tests, `expect_failures = [random_integer.oxygen_output]` expects the resource's own conditions to fail.

### `check` blocks — omens

```hcl
check "oxygen_margin" {
  assert {
    condition     = random_integer.oxygen_output.result >= 1.5 * local.oxygen_need
    error_message = "Thin margin: …"
  }
}
```

A `check` block lives at the top level, outside any resource, and its failures are **warnings**: plan and apply carry on, and print the warning at the end. Use it for health checks and "this is getting dangerous" signals that shouldn't stop a deploy: a certificate expiring in 20 days, a website that doesn't answer yet, a quota that's 90% full. A check can even contain its own scoped `data` block, to look at the world from the outside.

| | where | when it fails |
|---|---|---|
| `validation` | variable | error, before planning |
| `precondition` | resource/data `lifecycle`, or an `output` block | error, before that resource is planned |
| `postcondition` | resource/data `lifecycle` | error, after plan/apply of that resource |
| `check` | top level | **warning** |

<div class="compare">

🦀 **Rust:** `assert!` at the start of a function (precondition), `debug_assert!` on the return value (postcondition) — both panic. A `check` block is `log::warn!`.
🔴 **Terraform:** pre- and postconditions halt the cast; checks only report. One surprise: inside `terraform test`, a failing check *does* fail the run — unless you list it in `expect_failures`.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Unknown until apply.** A condition on a value that is `(known after apply)` can't be decided at plan time; the Engine defers it to apply. Pre- and postconditions on plan-time values fail early, which is what you want.
- **Postcondition failed → the resource exists anyway.** The apply stopped *after* creating it. Fix the cause and apply again.
- **Don't use a check for a hard requirement.** A warning in a CI log is read by nobody. If it must hold, make it a condition.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/04_multiplying_sigil/08_oaths_and_omens`

Swear the plant's oaths: a precondition on the colony size, a postcondition on the plant's output, and a `check` block that warns when the margin is thin. The Gatekeepers use `override_resource` to decide what the plant "turned out" to produce. After it passes, run `terraform apply -var colonists=55` a few times (destroy in between): sometimes it's fine, sometimes a warning, sometimes the oath breaks.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `lifecycle { precondition { condition = …  error_message = "…" } }`
- `lifecycle { postcondition { condition = self.attr … } }`
- `check "name" { assert { condition = …  error_message = "…" } }` — warning only
- tests: `expect_failures = [resource.name]` · `expect_failures = [check.name]`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the precondition</summary>

Inside the existing `lifecycle` block of `local_file.plant`: a `precondition` with `condition = var.colonists <= 60` and an `error_message`.

</details>
<details class="hint"><summary>Hint 2 — the postcondition</summary>

Inside `random_integer.oxygen_output`'s `lifecycle`: `condition = self.result >= local.oxygen_need`. A postcondition may use `self`; a precondition may not.

</details>
<details class="hint"><summary>Hint 3 — the check</summary>

A top-level `check "oxygen_margin" { assert { … } }` comparing `random_integer.oxygen_output.result` with `1.5 * local.oxygen_need`.

</details>
