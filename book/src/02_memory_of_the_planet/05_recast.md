# ⚔️ 2.5 — Recast

> *"Sometimes nothing in the ritual is wrong, and still the thing it made is broken. Then you recast just that one thing — and ward the ones that must never be recast."*

## ⚡ The Concept

### `terraform apply -replace=ADDR`

The configuration is right, but the real object is broken: a VM with a corrupted disk, a certificate that leaked, a glitching reactor core. You want *that one resource* destroyed and created again, without touching the configuration:

```bash
terraform plan  -replace=terraform_data.reactor_core   # see what it would do
terraform apply -replace=terraform_data.reactor_core
```

The plan marks it `# terraform_data.reactor_core will be replaced, as requested`. Everything that depends on its changed attributes follows (here: the core status file, which mentions the core's id). Add `-replace` several times to replace several resources.

This replaced the old `terraform taint ADDR` command, which marked a resource in state as "must be replaced next apply" without showing you a plan. `taint` still exists but is deprecated: `-replace` is reviewable, and doesn't change state until you apply.

### `prevent_destroy`

Some things must never be destroyed by accident: a database with customer data, the state bucket itself, the colony seed everything is derived from.

```hcl
resource "random_id" "colony_seed" {
  byte_length = 8

  lifecycle {
    prevent_destroy = true
  }
}
```

Any plan that would destroy it, whether by `destroy`, by a forced replacement, or by `-replace`, now **fails with an error**. The rest of the plan isn't applied either.

To really destroy it you first remove the ward (a reviewed code change), then destroy. The ward lives in the configuration: **delete the whole resource block, and the ward goes with it**, so the resource *will* be destroyed. `prevent_destroy` protects against accidental replacement, not against deletion of the code. For that: `removed` blocks (2.7) and code review.

<div class="compare">

🦀 **Rust:** `-replace` is like `cargo clean -p one_crate`: rebuild exactly one thing, on purpose. `prevent_destroy` is like a type without `Drop` you can't move out of: the compiler refuses the program that would lose it.
🔴 **Terraform:** `-replace=ADDR` forces one replacement in an otherwise normal plan; `prevent_destroy` makes any plan that would destroy that resource an error.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Replacing one resource cascades** to everything that uses its changed attributes. Read the plan.
- **`prevent_destroy` blocks `terraform destroy`** for the whole configuration. Once this quest passes, `terraform destroy` here fails until you remove the ward. That's the point.
- **Don't reach for `taint`** in new work; `-replace` does the same, reviewed.
- **Brackets in addresses** need shell quotes: `-replace='local_file.dome["north"]'`.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/02_memory_of_the_planet/05_recast`

Cast the ritual, recast only the reactor core with `-replace`, then ward the colony seed with `prevent_destroy` and watch `terraform plan -replace=random_id.colony_seed` refuse. The Oracle reads `out/ignitions.log`: at least two cores, one seed.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `terraform apply -replace=ADDR` (repeatable) · `terraform plan -replace=ADDR`
- `terraform taint` / `untaint`: deprecated predecessors
- `lifecycle { prevent_destroy = true }` → any destroying plan errors
- the ward is in the code: delete the block, lose the ward

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — "fewer than two cores"</summary>

`terraform apply` creates the first core. `terraform apply -replace=terraform_data.reactor_core` makes the second.

</details>
<details class="hint"><summary>Hint 2 — "the seed changed"</summary>

You destroyed everything at some point, so the log contains cores from two different seeds. No harm: recast the core with `-replace` once more, so the current seed has two ignitions.

</details>
<details class="hint"><summary>Hint 3 — the ward</summary>

A `lifecycle` block inside `random_id.colony_seed` with `prevent_destroy = true`. Then `terraform apply` once (nothing changes), and plan the forbidden replacement to see the error.

</details>
