# ⚔️ 2.1 — Stable and Fickle

> *"Ask the dice once, and write the answer down. A colony whose name changed every morning would have no name at all."*

## ⚡ The Concept

### Random values live in state

`random_pet`, `random_id`, `random_string`, `random_password`, `random_integer`… are **resources**, not functions. They roll the dice **once**, at create time, and the result is stored in state. Every later plan reads it back: same name, forever. That's exactly what you want for a bucket suffix, a generated password or a cluster name.

The question is: *when should it roll again?*

### `keepers`: roll again when these change

Every `random_*` resource has a `keepers` argument: a map of arbitrary strings. Changing *any* value in it forces the resource to be **replaced**, i.e. a new random value.

```hcl
resource "random_pet" "outpost" {
  length = 2
  keepers = {
    site = var.site        # new site → new name; anything else → same name
  }
}
```

Put in `keepers` exactly the inputs whose change should mean "this is a new thing now", nothing more.

### `terraform_data`: the built-in do-nothing resource

`terraform_data` (built into Terraform 1.4+, no provider needed) is a resource that creates nothing in the world. It's useful precisely *because* it lives in state:

| Argument | Effect |
|---|---|
| `input` | any value; stored in state and echoed back as the attribute `output`. Changing it is an **update in place** (same `id`). |
| `triggers_replace` | any value; changing it **replaces** the resource (new `id`). |

```hcl
resource "terraform_data" "drill" {
  input            = var.drill_depth   # recorded; change → update
  triggers_replace = var.site          # change → destroy + create
}
```

Uses you'll meet at work: an anchor for `replace_triggered_by` (2.3), a place to hang provisioners (2.2, 2.5), or a way to make a plain value "known after apply". (Older code uses `null_resource` from the `null` provider with a `triggers` map: same idea, `terraform_data` is its built-in successor.)

<div class="compare">

🦀 **Rust:** a `OnceLock<String>`: computed on first access, then the same value every time. `keepers` is like keying a cache: `HashMap<Site, Name>`. New key, new value.
🔴 **Terraform:** a `random_pet` computes once, stores in state, then returns the same value every plan, until a `keepers` value (the cache key) changes.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **`uuid()` and `timestamp()` are functions, not resources.** They return a new value on *every* plan, so anything using them changes on every apply. Need a stable random or a stable time? Use `random_uuid` or `time_static`.
- **Too much in `keepers`** means surprise replacements: a typo fix in the motto would rename the outpost (and replace everything that refers to the name).
- **Adding `keepers` to a live resource replaces it**, even when the values "didn't change": before, there were none.
- **`input` vs `triggers_replace`:** same kind of value, very different effect. Read the plan: `~` is update, `-/+` is replace.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/02_memory_of_the_planet/01_stable_and_fickle`

Make the outpost's name stable, except when the site changes. Fill in the drill rig so it records its depth (update in place) but is rebuilt when the site changes. The Gatekeepers apply four times in a row on the same planet and compare names and ids between runs.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `random_*`: rolled once, kept in state · `keepers = { k = v }` → change = new value
- `terraform_data`: `input` → `output` (update) · `triggers_replace` (replace)
- `~` update in place · `-/+` destroy then create · `+/-` create then destroy
- In tests: `run.<earlier_run>.<output>` compares across runs

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — keepers</summary>

`keepers` is a map argument inside `random_pet.outpost`. Which variable should be in it? (Only one.)

</details>
<details class="hint"><summary>Hint 2 — the drill</summary>

Two arguments, both straight from variables: `input = var.…` and `triggers_replace = var.…`.

</details>
