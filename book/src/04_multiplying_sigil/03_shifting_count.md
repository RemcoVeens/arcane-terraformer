# ⚔️ 4.3 — The Shifting Count

> *"The council abandoned the middle dome. By sunset the Engine had torn down the last one too, and rebuilt it with the wrong name on the door. Nobody had asked it to. Nobody had read the plan."*

## ⚡ The Concept

### Why `for_each` beats `count`

With `count`, an instance's identity is its **position**. Take three domes:

```hcl
variable "domes" { default = ["olympus", "tharsis", "utopia"] }

resource "local_file" "dome" {
  count    = length(var.domes)
  filename = "${path.module}/out/${var.domes[count.index]}.txt"
  # ...
}
```

State remembers `dome[0]` = olympus, `dome[1]` = tharsis, `dome[2]` = utopia. Now remove tharsis. The list becomes `["olympus", "utopia"]` and the Engine compares by index:

| address | before | after | plan |
|---|---|---|---|
| `dome[0]` | olympus | olympus | nothing |
| `dome[1]` | tharsis | **utopia** | `-/+` replace |
| `dome[2]` | utopia | — | `-` destroy |

You removed **one** dome and the Engine touches **two**. With files that's harmless. With virtual machines, databases or DNS records it's an outage. Every element after the removed one shifts.

With `for_each`, identity is the **key**. Remove tharsis and the plan is one line: `local_file.dome["tharsis"] will be destroyed`.

**Rule of thumb:** `count` for *how many identical things* (and for the 0-or-1 switch). `for_each` for *a collection of distinct things*. When in doubt, `for_each`.

### Refactoring what already stands: `moved`

Switching an existing resource from `count` to `for_each` changes every address: `dome[0]` becomes `dome["olympus"]`. To the Engine, that looks like "three objects disappeared, three new ones appeared": destroy and re-create. Tell it they're the same objects, with the `moved` blocks you met in [2.6 New Names](../02_memory_of_the_planet/06_new_names.md), now with instance keys:

```hcl
moved {
  from = local_file.dome[0]
  to   = local_file.dome["olympus"]
}
```

The plan then says `local_file.dome[0] has moved to local_file.dome["olympus"]` and changes nothing. A `moved` block is a note to the Engine (and to your colleagues) that lives in the code. Keep it for a while, so every workspace and every colleague's state gets migrated, then remove it. (The command-line alternative, `terraform state mv`, only fixes *your* state.)

<div class="compare">

🦀 **Rust:** `vec.remove(1)` shifts every later element down — anyone holding index 2 now points at nothing. A `HashMap` doesn't have that problem: removing `"tharsis"` leaves `"utopia"` alone.
🔴 **Terraform:** exactly the same, except that the "index holders" are real servers. And `moved` is like a `#[deprecated]` re-export: the old path still resolves to the new item.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Read the plan.** `-/+` on something you didn't mean to touch is the shifting count in action. CI pipelines that apply without a human reading the plan are how this reaches production.
- **`moved` must match exactly.** The new instance must have the same arguments too, or after the move the Engine will still update or replace it. Moving and changing at the same time makes plans hard to review.
- **`for_each` over a list of names?** Remember `toset()`.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/04_multiplying_sigil/03_shifting_count`

The ritual uses `count` and already stands on Mars. Run `just quest` first: the Oracle casts the ritual in a lab, abandons tharsis and shows you the plan. Then refactor to `for_each`, with `moved` blocks so the three standing domes are not touched. The Oracle checks both: migrating changes nothing, and abandoning tharsis unmakes only tharsis.

Try it yourself too: `terraform apply` the starter, refactor, `terraform plan` (with and without the `moved` blocks), `terraform apply`, then `terraform plan -var 'domes=["olympus","utopia"]'`.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `count` → identity is position (shifts!) · `for_each` → identity is the key
- `moved { from = res[0]  to = res["key"] }`
- Also for renames: `moved { from = local_file.old  to = local_file.new }`
- `terraform state mv 'res[0]' 'res["key"]'` — the imperative, one-state alternative

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the for_each</summary>

`for_each = toset(var.domes)`; then `var.domes[count.index]` becomes `each.key` (twice).

</details>
<details class="hint"><summary>Hint 2 — "would TOUCH the domes that already stand"</summary>

Without `moved` blocks the Engine sees `dome[0]`, `[1]`, `[2]` vanish and three keyed domes appear. Add one `moved` block per old index. Which name was at index 1 in the default list?

</details>
<details class="hint"><summary>Hint 3 — one moved block</summary>

```hcl
moved {
  from = local_file.dome[1]
  to   = local_file.dome["tharsis"]
}
```

</details>
