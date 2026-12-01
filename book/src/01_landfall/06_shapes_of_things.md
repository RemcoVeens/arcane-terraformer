# ⚔️ 1.6 — The Shapes of Things

> *"Tell the Engine what shape a thing has, and it will refuse every wrong shape at the door — instead of halfway through the ritual, with half a colony built."*

## ⚡ The Concept

### Primitive types

`string`, `number`, `bool`. Terraform converts between them when it safely can: `"5"` → `5`, `"true"` → `true`, `5` → `"5"`.

### Collection types — all elements the same type

| Type | Literal | Notes |
|---|---|---|
| `list(string)` | `["a", "b"]` | ordered, duplicates allowed, index with `[0]` |
| `set(string)` | `["a", "b"]` (converted) | unordered, **no duplicates**, no indexing |
| `map(number)` | `{ water = 400 }` | string keys, index with `["water"]` or `.water` |

### Structural types — each field its own type

```hcl
type = object({
  name      = string
  latitude  = number
  elevation = optional(number, -2600)   # may be left out; then -2600
})

type = tuple([string, number, bool])     # fixed length, per-position type
```

Extra fields passed to an `object` are silently dropped. Missing required fields are an error — unless they're `optional()`. `optional(type)` without a default gives `null`.

### `any`

`type = any` accepts whatever comes in, and the shape is decided by the value. Handy in rare generic modules, but it moves every mistake from "the door" to "somewhere deep in the ritual". Avoid it.

<div class="compare">

🦀 **Rust:** `Vec<String>`, `HashSet<String>`, `HashMap<String, u32>`, `struct Site { name: String, elevation: Option<i32> }`.
🔴 **Terraform:** `list(string)`, `set(string)`, `map(number)`, `object({ name = string, elevation = optional(number) })`. Same toolbox — but checked when values arrive, not at compile time.

</div>

### Trying things out: `terraform console`

```bash
$ terraform console
> toset(["a", "b", "a"])
toset(["a", "b"])
> length({ water = 400, seeds = 37 })
2
> type(["a", 1])
tuple([string, number])
```

## ⚠️ Pitfalls

<div class="pitfall">

- **`list` and `tuple`, `map` and `object` look identical as literals.** `["a", 1]` is a tuple; it only becomes a list if a type constraint says so (and then `1` becomes `"1"`).
- **`==` doesn't convert.** `"400" == 400` is `false`. Convert at the door with a type constraint.
- **Sets have no order** — you can't write `var.crew[0]` on a `set`.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/01_landfall/06_shapes_of_things`

Replace each `type = any` with a precise type: a set of strings, a map of numbers, and an object with an optional `elevation` defaulting to `-2600`.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `string` `number` `bool` · `list(T)` `set(T)` `map(T)` · `object({ k = T })` `tuple([T, U])`
- `optional(T)` · `optional(T, default)` (only inside `object`)
- `terraform console` · `type(x)` · `toset()` `tolist()` `tomap()`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — crew & supplies</summary>

`set(string)` and `map(number)`.

</details>
<details class="hint"><summary>Hint 2 — landing_site</summary>

```hcl
type = object({
  name      = string
  latitude  = number
  longitude = number
  elevation = optional(number, -2600)
})
```

</details>
