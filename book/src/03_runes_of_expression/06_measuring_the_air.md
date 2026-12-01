# ⚔️ 3.6 — Measuring the Air

> *"The instruments speak in a crude tongue: letters, bars and digits. Cut the words apart, weigh the numbers, and say in one sentence what the air is doing."*

## ⚡ The Concept

### Strings

| Function | Example → result |
|---|---|
| `split(sep, s)` | `split("\|", "JZ-01\|co2\|953.5")` → `["JZ-01", "co2", "953.5"]` |
| `join(sep, list)` | `join(", ", ["CO2", "O2"])` → `"CO2, O2"` |
| `upper(s)` / `lower(s)` | `upper("co2")` → `"CO2"` |
| `replace(s, find, with)` | `replace("a_b_c", "_", " ")` → `"a b c"` |
| `trimspace(s)`, `trimprefix`, `trimsuffix` | `trimspace("  x \n")` → `"x"` |
| `startswith`, `endswith`, `strcontains` | `endswith("log.txt", ".txt")` → `true` |
| `substr(s, offset, length)` | `substr("JZ-01", 0, 2)` → `"JZ"` |
| `format(spec, …)` | `format("%s: %.1f", "co2", 961)` → `"co2: 961.0"` |

`format` uses printf-style verbs: `%s` string, `%d` integer, `%.2f` number with 2 decimals, `%5d` padded, `%q` quoted. `formatlist` does the same for every element of a list.

`replace` treats `find` as a **regular expression** when it's wrapped in slashes: `replace(s, "/[^a-z0-9]+/", "-")`.

### Regular expressions

```hcl
regex("[0-9]+", "JZ-07")                     # → "07"         (the first match)
regex("^([A-Z]+)-([0-9]+)$", "JZ-07")         # → ["JZ", "07"] (capture groups)
regexall("[0-9]+", "a1b22")                   # → ["1", "22"]  (every match)
```

`regex` **fails** when nothing matches — combine with `can()` to test (`can(regex("^sol", s))`), or use `regexall` and check its `length`.

### Numbers

`min(…)`, `max(…)`, `sum(list)`, `abs`, `ceil`, `floor`, `pow`, `log`, `parseint("ff", 16)`. There is **no `round()`**: use `floor(x + 0.5)`, or `format("%.2f", x)` when you need a string anyway.

### Expanding a list into arguments: `...`

`min` and `max` take *separate* arguments, not a list. To pass a list, expand it with `...` after the last argument:

```hcl
max(3, 9, 4)            # → 9
max(local.values...)    # the list's elements become the arguments
sum(local.values)       # sum is the odd one out: it takes a list
```

<div class="compare">

🦀 **Rust:** `line.split('|').collect::<Vec<_>>()`, `v.join(", ")`, `format!("{:.1}", x)`, `v.iter().copied().fold(f64::MIN, f64::max)`, `Regex::new(…)?.captures(s)`.
🔴 **Terraform:** `split("|", line)`, `join(", ", v)`, `format("%.1f", x)`, `max(v...)`, `regex(…, s)`. Note the argument order: the *separator comes first* in both `split` and `join`.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **`split` gives strings.** `"953.5"` is not a number: `tonumber()` it before doing maths (or let a function that wants numbers convert it).
- **`max(list)` is an error** — "number required, but have list". Expand it: `max(list...)`.
- **`max()` with an empty list fails too.** Guard with `length(x) > 0 ? max(x...) : 0`.
- **`"%d"` wants a whole number.** `format("%d", 1.5)` fails; use `%.0f` or `%v`.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/03_runes_of_expression/06_measuring_the_air`

Take the telemetry lines apart with `split`, collect the co2 values as numbers, fix the scribe's `max`/`min`, then measure and write the headline with `format`. Finish with `replace`/`upper` and a `regex`. A second Gatekeeper run sends other telemetry, so derive everything.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `split(sep, s)` `join(sep, l)` `upper` `lower` `replace(s, find, with)` `trimspace` `substr`
- `format("%s %d %.2f", …)` · `formatlist`
- `regex(re, s)` · `regexall(re, s)` · `can(regex(…))`
- `min(a, b…)` `max(list...)` `sum(list)` `floor` `ceil` `abs` · `tonumber("1.5")`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — fields & co2_values</summary>

`fields` is a `for` over `var.raw_lines` that `split`s each line. Then `f[1]` is the gas and `f[2]` the value: filter on the gas and `tonumber` the value.

</details>
<details class="hint"><summary>Hint 2 — peak, lowest, total, headline</summary>

`max(local.co2_values...)`. `sum` takes the list as it is. The headline is `format("CO2: %d readings, peak %.1f, low %.1f", <count>, <peak>, <lowest>)`.

</details>
<details class="hint"><summary>Hint 3 — gas_list & sensor_numbers</summary>

`join(", ", distinct([for f in local.fields : upper(f[1])]))`. For the sensors: `tonumber(regex("[0-9]+", f[0]))` for each `f`.

</details>
