# 🏗️ Project 3.9 — The Atmosphere Report

> *"Every sol the Council asks the same question: can we breathe yet? Every sol the instruments answer with ten thousand numbers. Give the Council one page — and give the machines one file."*

This project uses every rune of Chapter 3: locals, `for` expressions with grouping and filters, splat, collection and number functions, `try`, `templatefile` with directives and strip markers, and `jsonencode`. No new concepts, except one lesson about numbers.

### Numbers that never end

Terraform computes with *arbitrary precision*: `4205 / 3` is `1401.666…` with about 150 digits. Writing such a number into a file goes wrong in a surprising way: the plan holds all 150 digits, but by the time the provider writes the file the value has passed through a 64-bit float and lost most of them. The Engine notices that the file's content differs from what it planned and stops with:

```
Error: Provider produced inconsistent final plan
… produced an invalid new value for .content
```

It looks like a provider bug, but the cure is yours: **round before you write**. Terraform has no `round()`, but `tonumber(format("%.2f", x))` rounds to two decimals (and `floor(x + 0.5)` to a whole number).

## 📐 Specification

**`variables.tf`** is given: `colony` (string, default `"Ares Prime"`), `sol` (number), `readings` (list of `{ station, gas, value }`), `thresholds` (map of numbers, default `{}`).

**`main.tf`** — locals:

| Local | Value |
|---|---|
| `stations` | the distinct station names, sorted |
| `values_by_gas` | gas → list of all its values |
| `stats` | gas → `{ count, min, max, avg }`, `avg` = the mean rounded to 2 decimals |
| `alerts` | a list of `{ station, gas, value, limit }` for each reading whose value is **above** `var.thresholds[gas]`, in reading order. A gas without a threshold never alerts — and must not cause an error. |

Resources:

- `local_file.report` → `out/atmosphere-report.md`, rendered from **`templates/report.md.tftpl`** (you create it) with the template variables `colony`, `sol`, `stations`, `stats` and `alerts`.
- `local_file.summary` → `out/summary.json`: `jsonencode` of `{ colony, sol, stations, gases = <stats>, alerts }`.

**`outputs.tf`** — `stats`, `alert_count`, `report_path`, `summary_path`.

**The report.** With the Gatekeepers' readings it looks exactly like this:

```markdown
# Atmosphere Report — Ares Prime, sol 42

Stations: gale, jezero, olympus

## Gases

- CH4: avg 12.00 · min 12 · max 12 · 1 reading
- CO2: avg 951.50 · min 940 · max 963 · 4 readings
- O2: avg 1400.00 · min 1300 · max 1500 · 3 readings

## Alerts

- ⚠️ gale: O2 at 1500 (limit 1450)
- ⚠️ olympus: CO2 at 963 (limit 960)
```

- one line per gas (alphabetical), gas names in capitals, `avg` with two decimals, and `1 reading` but `4 readings`;
- one line per alert, in reading order; with no alerts the section reads `All clear. The air holds.` instead;
- exactly one blank line between blocks as shown, no trailing spaces, and the file ends with a single newline.

## 🎯 Your Quest

<div class="quest">

🏗️ **Project:** `quests/03_runes_of_expression/09_project_atmosphere_report`

Compute the locals, write the template, render and encode. Use `terraform console` to inspect `local.values_by_gas` and `local.stats` while you work (`terraform console -var-file=play.tfvars`). When the Gatekeepers bow, write a real report:

```bash
just play 3      # apply with play.tfvars, then show the report and the summary
just unplay 3    # destroy it again
```

Then change `play.tfvars`: lower a threshold, add a station, and play again.

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — stations and values_by_gas</summary>

`sort(distinct(var.readings[*].station))`. For the grouping, Quest 3.5: `{ for r in var.readings : r.gas => r.value... }`.

</details>
<details class="hint"><summary>Hint 2 — stats</summary>

A `for` over `local.values_by_gas` producing an object per gas:

```hcl
stats = {
  for gas, vals in local.values_by_gas : gas => {
    count = length(vals)
    min   = min(vals...)
    # max, avg …
  }
}
```

</details>
<details class="hint"><summary>Hint 3 — alerts without errors</summary>

`var.thresholds[r.gas]` fails for a gas that has no threshold. Wrap the *comparison* in `try(…, false)` and use it as the `for`'s `if`. To build the alert object, `merge(r, { limit = … })` saves typing.

</details>
<details class="hint"><summary>Hint 4 — the template</summary>

Put every directive on its own line ending in `~}`. The singular/plural is an inline `%{ if s.count == 1 }reading%{ else }readings%{ endif }`. Around the alerts, an outer `%{ if length(alerts) == 0 ~}` … `%{ else ~}` … `%{ endif ~}` holding the `for`.

</details>
