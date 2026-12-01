# ⚔️ 2.4 — The Unbroken Shelter

> *"Raise the new dome first. Only then lower the old one. A mage who does it the other way round has cold colonists, briefly."*

## ⚡ The Concept

### Replacement order

When an argument that "forces replacement" changes, the Engine by default **destroys first, then creates** (`-/+` in the plan). That's the safe default: many things can't exist twice under the same name. But it means downtime: between the two steps, there is nothing.

### `create_before_destroy`

```hcl
lifecycle {
  create_before_destroy = true
}
```

flips the order: create the new object, repoint everything that depends on it, then destroy the old one (`+/-` in the plan). This is how you replace a load balancer's certificate or a server behind DNS without an outage.

The old object becomes **deposed** for a moment: still in state, scheduled for destruction. If the apply fails half-way, the next plan cleans up deposed objects.

### The catch: two objects at once

For a moment, old and new exist side by side. If they need the same *unique name*, the create fails ("already exists"), or worse: for a file, the new one overwrites the old, and destroying the old then deletes the new one's file. Try it in this quest.

The fix is always the same: make the name **unique per version**, typically a suffix from a hash of the inputs, or from a `random_id` with `keepers`, or the provider's `name_prefix` argument where it exists.

```hcl
filename = "${path.module}/out/shelter-${substr(sha1(var.design), 0, 8)}.txt"
```

### It spreads

`create_before_destroy` is **contagious**: everything a CBD resource depends on is also handled create-before-destroy when they're replaced together (otherwise the order would be impossible). Terraform does this automatically; it's why you sometimes see `+/-` on resources you didn't mark.

<div class="compare">

🦀 **Rust:** `let new = build()?; let old = std::mem::replace(&mut slot, new); drop(old);` — the slot is never empty. A failing `build()` leaves the old value in place.
🔴 **Terraform:** `create_before_destroy` is exactly that: create, swap, destroy. A failed create leaves the old resource standing.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Fixed unique names + CBD = collision.** Cloud APIs answer "already exists"; local files silently delete each other.
- **It doesn't remove all downtime by itself**: things that *use* the resource must switch over too (DNS TTLs, connections).
- **Read the plan symbol:** `-/+` means destroy first, `+/-` means create first.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/02_memory_of_the_planet/04_unbroken_shelter`

Make the shelter's replacement create-before-destroy, and give every design its own filename. The Gatekeepers redesign the shelter and check the right file survives; the Oracle redesigns it in a scratch planet and checks the order of the plan.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `lifecycle { create_before_destroy = true }`
- `-/+` destroy then create (default) · `+/-` create then destroy
- unique names: `sha1(x)`, `substr(s, start, len)`, `random_id` + `keepers`, `name_prefix`
- `terraform show -json plan | jq '.resource_changes[].change.actions'` → `["create","delete"]`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the order</summary>

One `lifecycle` block inside `local_file.shelter`, with one boolean in it.

</details>
<details class="hint"><summary>Hint 2 — the name</summary>

Replace the fixed filename with the expression from the TODO. Each design gets its own 8-character fingerprint.

</details>
