# ⚔️ 4.6 — Unfolding Blocks

> *"Some sigils are not one shape but a shape with pockets: an airlock here, a ward there. You cannot count the pockets in advance. So you write one pocket, and tell it to unfold."*

## ⚡ The Concept

### Nested blocks

Some resource arguments are not `name = value` but **nested blocks**, which you can repeat:

```hcl
resource "docker_container" "dome" {
  name  = "dome-tharsis"
  image = "nginx:alpine"

  ports {
    internal = 8080
    external = 18080
  }
  ports {
    internal = 8081
    external = 18081
  }
}
```

Cloud providers are full of them: `ingress` rules in a security group, `setting`s on an app, `rule`s on a bucket's lifecycle policy. Writing them by hand breaks the moment the number depends on a variable.

### `dynamic`

A `dynamic` block generates one nested block per element of a collection:

```hcl
dynamic "ports" {                 # the name of the nested block to generate
  for_each = var.airlocks         # a map, set or list
  content {                       # the body of each generated block
    internal = ports.value
    external = ports.value + 10000
  }
}
```

Inside `content`, the current element is called after the block (`ports.key`, `ports.value`), unless you choose another name with `iterator = airlock` (then `airlock.key`, `airlock.value`). Over a list, `.key` is the index. Zero elements → zero blocks.

### Why the docker provider?

None of the local providers we use (`local`, `random`, `null`, `time`) has a single nested block in its schema, and `dynamic` only works inside resource, data, provider and provisioner blocks. So this quest borrows the `docker` provider from Chapter 8, and the Gatekeepers use a **mock provider** (`mock_provider "docker" {}` — Chapter 7 explains them): it knows the docker schema but never talks to a Docker daemon. You don't need Docker, and `terraform plan` works without it too.

<div class="compare">

🦀 **Rust:** a `macro_rules!` with a `$( … )*` repetition: one template, expanded once per input.
🔴 **Terraform:** `dynamic "ports" { for_each = …  content { … } }` expands into N `ports { … }` blocks before anything else happens.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Don't overuse it.** A ritual made only of `dynamic` blocks is hard to read. Use it when the number of blocks really varies; write two static blocks by hand if there are always two.
- **The iterator is not `each`.** Inside `content` it's `ports.value` (or your `iterator` name). `each.value` there means the *resource's* `for_each`, if it has one.
- **Arguments vs blocks.** `dynamic` only makes *blocks*. For a map- or list-typed *argument* (like `env = [...]`), just pass the value.
- **Meta-argument blocks** such as `lifecycle` can't be generated with `dynamic`.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/04_multiplying_sigil/06_unfolding_blocks`

Replace the hand-written `ports` and `labels` blocks with `dynamic` blocks driven by `var.airlocks` and `var.wards`. Then try `terraform plan -var 'airlocks={north=8080}'` and look at the plan.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `dynamic "BLOCK" { for_each = coll  iterator = it  content { … it.key … it.value … } }`
- default iterator name = the block name
- over a list: `.key` = index, `.value` = element
- `mock_provider "x" {}` in a test — schema without a real backend

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the shape</summary>

`dynamic "ports" { for_each = var.airlocks  content { … } }` — the block's name in quotes, then `for_each`, then the body inside `content`.

</details>
<details class="hint"><summary>Hint 2 — the ports</summary>

The airlock's port is `ports.value`. The airlock's name is `ports.key` (not needed here).

</details>
<details class="hint"><summary>Hint 3 — the labels</summary>

```hcl
dynamic "labels" {
  for_each = var.wards
  iterator = ward
  content {
    label = ward.key
    value = …
  }
}
```

</details>
