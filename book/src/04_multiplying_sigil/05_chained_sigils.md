# ⚔️ 4.5 — Chained Sigils

> *"One sigil raises the keepers. The second does not ask who should be commissioned. It looks at the keepers, and commissions each one it finds."*

## ⚡ The Concept

A resource with `for_each` *is* a map: key → instance object. So it can feed the `for_each` of the next resource directly:

```hcl
resource "random_pet" "keeper" {
  for_each = { for name, d in var.domes : name => d if d.staffed }
  length   = 2
}

resource "local_file" "commission" {
  for_each = random_pet.keeper          # same keys as the keepers

  filename = "${path.module}/out/commission-${each.key}.txt"
  content  = "${each.value.id} keeps ${each.key}.\n"
}
```

- `each.key` is the keeper's key (the dome name).
- `each.value` is the **whole keeper instance**: `each.value.id`, `each.value.length`, every attribute.
- The second resource follows the first: filter changes, new domes, removed domes — the commissions always match the keepers one-to-one, and you wrote the filter only once.

This is called **chaining** `for_each`. It's how you say "a DNS record for every load balancer", "a policy attachment for every role", "a monitor for every service".

Other values you still need come from the original input by key: `var.domes[each.key].biome`.

### Keys must be known, values may not

The keepers' names (`.id`) are unknown until they are created. That's fine: `for_each` only needs to know the **keys** at plan time, and those come from `var.domes`. The plan shows `local_file.commission["olympus"]` with `content = (known after apply)`.

<div class="compare">

🦀 **Rust:** `let commissions: BTreeMap<_, _> = keepers.iter().map(|(dome, k)| (dome.clone(), Commission::for_keeper(k))).collect();`
🔴 **Terraform:** `for_each = random_pet.keeper` — the map *is* the resource. And the dependency (keepers before commissions) comes for free.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Repeating the filter** (`for_each = { for … if d.staffed }` twice) works until someone changes one copy. Chain instead.
- **`each.value` is the instance, not the input.** In the commission, `each.value.biome` doesn't exist — the keeper has no biome. Look it up: `var.domes[each.key].biome`.
- **Chaining from `count`** gives a list, which `for_each` refuses. One more reason for `for_each` everywhere.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/04_multiplying_sigil/05_chained_sigils`

Commission every keeper by chaining `for_each` from `random_pet.keeper`, and output a map from dome to keeper name. Then `terraform apply` and set `staffed = true` for tharsis: the plan adds a keeper *and* its commission.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `for_each = other_resource` — one instance per instance of the other
- `each.value.<attr>` — the other resource's attributes
- `var.input[each.key]` — the original input for this key
- `{ for k, r in res : k => r.attr }` — a map of one attribute

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the for_each</summary>

`for_each = random_pet.keeper` — no brackets, no `[*]`, the whole resource.

</details>
<details class="hint"><summary>Hint 2 — the content</summary>

The keeper's name is `each.value.id`; the dome name is `each.key`; the biome is `var.domes[each.key].biome`.

</details>
<details class="hint"><summary>Hint 3 — the output</summary>

A `for` expression over `random_pet.keeper`, with two loop variables: `{ for dome, pet in … : dome => … }`.

</details>
