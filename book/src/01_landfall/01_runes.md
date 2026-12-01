# ⚔️ 1.1 — The Grammar of Runes

> *"A ritual with one wrong glyph is not a weaker ritual. It is no ritual at all."*

## ⚡ The Concept

HCL has a tiny grammar: **blocks**, **arguments** and **expressions**.

### Blocks

```hcl
resource "local_file" "log" {     # type, then zero or more labels
  filename = "log.txt"            # arguments inside { }

  lifecycle {                     # blocks can nest
    prevent_destroy = true
  }
}
```

The block type decides how many labels there are: `output` takes one (its name), `resource` takes two (resource type and name), `terraform` takes none. The `{` must be on the same line as the labels, and the `}` on a line of its own.

### Arguments

`name = expression`. One per line. No semicolons, no commas between arguments.

### Values

```hcl
name     = "Ares Prime"            # string: double quotes only
greeting = "Hi ${var.name}!"       # string with interpolation
crew     = 12                      # number (no separate int/float)
alive    = true                    # bool: true / false, lowercase
crew     = ["Ilya", "Noor"]        # list/tuple: [ ], commas between items
supplies = { water = 400 }         # map/object: { key = value }
nothing  = null                    # "not set"
```

Inside `{ }` you can separate entries with newlines *or* commas. Inside `[ ]` you need commas (a trailing comma is fine).

### Comments

```hcl
# a line comment (preferred)
// also a line comment
/* a block
   comment */
```

<div class="compare">

🦀 **Rust:** `'a'` is a char and `"a"` a string · 🔴 **HCL:** there are no single quotes at all. `'Ares'` is a syntax error.

🦀 **Rust:** `let crew = 12;` · 🔴 **HCL:** `crew = 12` — no `let`, no `;`, and it's an argument of a block, not a statement.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **`True` vs `true`.** `True` isn't a typo for the Engine — it's a *reference* to something called `True`, which doesn't exist. Read that error message carefully; you'll see "reference" errors a lot.
- **Missing `}`.** The error points at the *end of the file*, not at the block that's unclosed. Count your braces.
- **Fix one error at a time.** The parser stops early, so one mistake can hide the next.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/01_landfall/01_runes`

❌ The Engine can't read this ritual. Fix the five marked mistakes, one at a time, reading each error.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `"string"` · `"hi ${x}"` · `12` · `3.14` · `true`/`false` · `null`
- `[a, b, c]` · `{ key = value, other = value }`
- `#` / `//` / `/* */` comments
- Block: `type "label" ... {` … `}` — braces on their own lines

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — reading the errors</summary>

The first error says `Invalid character` and points at a `'`. HCL only knows double quotes.

</details>
<details class="hint"><summary>Hint 2 — the middle three</summary>

`value 12` is missing its `=`. `True` should be `true`. A list needs commas: `["Ilya", "Noor", "Tomas"]`.

</details>
<details class="hint"><summary>Hint 3 — the last one</summary>

The `output "supplies"` block opens a `{` that is never closed. Add a `}` on its own line at the end.

</details>
