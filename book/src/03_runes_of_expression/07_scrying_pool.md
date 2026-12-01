# ⚔️ 3.7 — The Scrying Pool

> *"Before the mage speaks a ritual, she looks into the pool. The pool answers every question about what is — instantly, and without consequence."*

## ⚡ The Concept

### `terraform console`

The console is Terraform's REPL. Started inside a configuration folder, it knows the module's variables, locals, functions — and, if there's state, the resources:

```bash
$ cd quests/03_runes_of_expression/07_scrying_pool
$ terraform console
> local.crew_log
> length(local.crew_log)
> [for n in local.crew_log : upper(n)]
> exit
```

It never changes anything, so it's the safe place to try an expression before you put it in a ritual. Professionals keep one open all day. Some tricks:

- `terraform console -var 'sol=7'` or `-var-file=…` to set variables.
- One-shot from a script: `echo 'max(1, 5)' | terraform console`.
- After `terraform apply`, `local_file.x.content` shows real attributes from state.
- If the configuration uses providers, run `terraform init` first.

### Asking about types: `type()`

`type(x)` (console only) tells you what the Engine thinks a value *is*:

```
> type(["a", "b"])
tuple([
    string,
    string,
])
> type(tolist(["a", "b"]))
list(string)
```

A literal `[…]` is a **tuple** and `{…}` an **object**: each element keeps its own type. They become `list`/`set`/`map` only when converted — by a type constraint, a function argument, or explicitly.

### Type conversion

| Function | Converts to | Notes |
|---|---|---|
| `tostring(x)` | string | `tostring(5)` → `"5"`, `tostring(true)` → `"true"` |
| `tonumber(x)` | number | `tonumber("5.5")` → `5.5`; `tonumber("abc")` **fails** |
| `tobool(x)` | bool | only `"true"`/`"false"` |
| `tolist(x)` | list | all elements to one common type |
| `toset(x)` | set | drops duplicates; a set of strings comes out **sorted** |
| `tomap(x)` | map | all values to one common type |

The "one common type" rule is the interesting part: `tomap({ n = 1, s = "x" })` can only succeed by turning `1` into `"1"`. The Engine does such conversions silently whenever a type must be unified — in collections, conditionals, function arguments.

Most of the time you don't call these yourself: a variable's `type`, or a function's parameter types, convert for you. `sum(["1", "2"])` works, because `sum` wants numbers and `"1"` can be one.

<div class="compare">

🦀 **Rust:** `evcxr` or a scratch `fn main` with `dbg!()` — and `std::any::type_name_of_val(&x)`. Conversions are explicit (`parse::<f64>()`, `.collect::<HashSet<_>>()`).
🔴 **Terraform:** `terraform console` with `type(x)`. Conversions are mostly *implicit* — which is why it pays to look.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Sets lose order *and* get sorted** — `toset(["b", "a"])` is `["a", "b"]`. Never rely on the original order of something that went through a set.
- **Silent string conversion.** A map with one string value turns all its numbers into strings. Then `m.co2 == 953` is `false` (it's `"953"`).
- **`type()` only exists in the console.** Don't put it in a ritual.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/03_runes_of_expression/07_scrying_pool`

No ritual to write. Open the console in the quest folder, explore the pool in `main.tf`, and write five answers into `answers.txt`. The Oracle checks them. (The pool itself must stay as it is — a Gatekeeper watches it.)

</div>

## 📜 The Grimoire

<div class="grimoire">

- `terraform console` · `-var` `-var-file` · `echo 'expr' | terraform console`
- `type(x)` (console only) · `[…]` is a tuple, `{…}` an object
- `tostring` `tonumber` `tobool` `tolist` `toset` `tomap`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — getting in</summary>

`cd quests/03_runes_of_expression/07_scrying_pool && terraform console`, then type `local.crew_log`. Every question in `answers.txt` names the expression to try.

</details>
<details class="hint"><summary>Hint 2 — questions 1 to 3</summary>

`length(toset(local.crew_log))`, `tolist(toset(local.crew_log))[0]` and `sum(local.raw_pressures)` — type them, and copy what the pool says.

</details>
<details class="hint"><summary>Hint 3 — questions 4 and 5</summary>

Type the expressions exactly as asked. For a multi-line answer like `tuple([ … ])`, write it on one line in `answers.txt`; spacing doesn't matter.

</details>
