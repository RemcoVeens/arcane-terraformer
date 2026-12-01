# ⚔️ 2.3 — Wards

> *"Some things the Engine must never touch again once made. Others must fall the moment their neighbour changes. You tell it which, with wards."*

## ⚡ The Concept

Every resource can have a `lifecycle` block: **meta-arguments** that change how the Engine treats it, whatever its type. This quest covers two of them; 2.4 and 2.5 the other two.

### `ignore_changes`: the Engine stops caring about some arguments

```hcl
resource "local_file" "founding_stone" {
  filename = "${path.module}/out/founding_stone.txt"
  content  = "Founded under governor ${var.governor}.\n"

  lifecycle {
    ignore_changes = [content]
  }
}
```

The argument is used **at create time**. After that, differences between config and state for `content` are ignored: no update, no replacement.

Real-world uses: an autoscaler changes `desired_count` and Terraform shouldn't fight it; another tool adds `tags`; a password is set once and then rotated outside Terraform. `ignore_changes = all` ignores every argument (rarely a good idea).

### `replace_triggered_by`: fall when a neighbour changes

```hcl
resource "random_id" "reactor_key" {
  byte_length = 8

  lifecycle {
    replace_triggered_by = [terraform_data.reactor]
  }
}
```

Whenever the referenced resource is **updated or replaced** in a plan, this one is replaced too, even though none of its own arguments changed. You can reference a whole resource or one attribute (`terraform_data.reactor.output`), but only resources, not variables. That's why `terraform_data` is the classic adapter: put a variable in its `input`, then trigger on the `terraform_data`.

Compare with `keepers` (2.1): `keepers` only exists on `random_*` resources and only watches values; `replace_triggered_by` works on *any* resource and also fires when the neighbour is replaced for any reason (even a manual `-replace`).

<div class="compare">

🦀 **Rust:** `ignore_changes` is like a `#[serde(skip_deserializing)]` field: set once, later input doesn't touch it. `replace_triggered_by` is a cache invalidation: "if the reactor changed, drop the key".
🔴 **Terraform:** both are just declarations in `lifecycle`; the plan shows their effect (`# forces replacement` / `replace_triggered_by` in the plan's reason line).

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **`lifecycle` values must be literal.** No variables, no expressions: `ignore_changes = var.x` is an error. It's decided before anything is evaluated.
- **`ignore_changes` hides drift you might care about.** If someone changes the real thing, the plan won't tell you. Ignore as little as possible.
- **`ignore_changes` doesn't stop replacement caused by other arguments.** Only the listed ones are ignored.
- **`replace_triggered_by` doesn't fire on create.** Adding a brand-new referenced resource doesn't replace anything; only a later change to it does.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/02_memory_of_the_planet/03_wards`

Ward the founding stone so a new governor doesn't re-carve it, and make the reactor key rotate whenever the reactor changes. The Gatekeepers apply three times: first governor, new governor, new reactor.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `lifecycle { ignore_changes = [arg, other_arg] }` · `ignore_changes = all`
- `lifecycle { replace_triggered_by = [type.name, type.name.attr] }`
- `lifecycle` arguments are literal: no variables
- plan shows `# forces replacement` and `replace_triggered_by` reasons

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — where</summary>

Both wards go in a `lifecycle { … }` block *inside* the resource they protect: the stone, and the key.

</details>
<details class="hint"><summary>Hint 2 — what</summary>

`ignore_changes` takes a list of argument names, written bare (no quotes): `[content]`. `replace_triggered_by` takes a list of resource references.

</details>
