# ⚔️ 4.0 — Many Hands

> *"The apprentice wrote the habitat sigil three times. The master crossed out two of them and wrote a number in the margin."*

## ⚡ The Concept

### `count`

`count` is a **meta-argument**: it belongs to Terraform itself, not to the provider, and works on every resource (and data source, and module). It says *how many* instances of this block to make.

```hcl
resource "local_file" "habitat" {
  count    = 3
  filename = "${path.module}/out/habitat-${count.index}.txt"
  content  = "Habitat ${count.index + 1}\n"
}
```

- Inside the block, `count.index` is the number of the current instance: `0`, `1`, `2`.
- `count` must be a whole number, `0` or more, known at **plan** time. A variable is fine; the result of a resource that doesn't exist yet (like a random number) is not.
- `count = 0` is allowed and very useful: no instances at all (next quest).

### Addresses and references

With `count`, the resource becomes a **list** of instances. Each has its own address and its own place in state:

```
local_file.habitat[0]
local_file.habitat[1]
local_file.habitat[2]
```

```hcl
local_file.habitat[0].filename      # one instance
local_file.habitat[*].filename      # splat: a list with the filename of every instance
length(local_file.habitat)          # how many there are
```

The **splat** `[*]` is shorthand for `[for h in local_file.habitat : h.filename]`.

<div class="compare">

🦀 **Rust:** `(0..n).map(|i| Habitat::new(i)).collect::<Vec<_>>()` — and you'd index it with `habitats[0]`.
🔴 **Terraform:** `count = n` with `count.index` is the same idea, but each element is a separately tracked object in state. `habitats[*].filename` is `habitats.iter().map(|h| &h.filename)`.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Off by one.** `count.index` starts at 0. Humans start at 1: write `count.index + 1` in text meant for humans.
- **`[0]` on an empty list.** `local_file.habitat[0]` is an error when `count = 0`. The next quest shows how to reference something that may not exist.
- **Without `count`, no index.** Once a resource has `count`, *every* reference needs an index or a splat: `local_file.habitat.filename` is an error.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/04_multiplying_sigil/00_many_hands`

Raise `var.habitat_count` habitats with one resource block, then output the first habitat's filename and the list of all of them. Afterwards run `terraform plan -var habitat_count=5` and look at the addresses in the plan.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `count = N` · `count.index` (0-based)
- Address: `type.name[i]`
- `res[*].attr` — splat: list of `attr` of every instance
- `length(res)` — how many instances

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — where count goes</summary>

`count` is just another line in the resource block, conventionally the first one, followed by a blank line:

```hcl
resource "local_file" "habitat" {
  count = var.habitat_count

  filename = "..."
  content  = "..."
}
```

</details>
<details class="hint"><summary>Hint 2 — the content</summary>

`"Habitat ${count.index + 1} of ${var.habitat_count}\n"` — arithmetic works inside `${ }`.

</details>
<details class="hint"><summary>Hint 3 — the outputs</summary>

`local_file.habitat[0].filename` and `local_file.habitat[*].filename`.

</details>
