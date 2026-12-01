# ⚔️ 3.2 — Scrolls of Pattern

> *"Some rituals are too long to speak in one breath. Write them on a scroll, leave blanks for the names, and let the Engine fill them in."*

## ⚡ The Concept

### `templatefile(path, vars)`

Long texts — config files, scripts, reports, cloud-init — don't belong inside `.tf` files. Put them in a **template file** and render it:

```hcl
resource "local_file" "bulletin" {
  filename = "${path.module}/out/bulletin.txt"
  content = templatefile("${path.module}/templates/bulletin.tftpl", {
    station  = var.station
    readings = var.readings
  })
}
```

`templates/bulletin.tftpl`:

```
Bulletin of ${station}
%{ for gas, value in readings ~}
${upper(gas)}: ${value}
%{ endfor ~}
```

- The file uses exactly the template syntax of Quest 3.1: `${ }`, `%{ }`, `~`. It's a plain flush-left text file, so there's no indentation trouble — and `terraform fmt` leaves it alone, so the spaces inside `%{ for … ~}` are fine.
- Inside the template you write `station`, not `var.station`: the template sees **only** the variables you pass in the map. No `var.`, no `local.`, no resources.
- All functions are available inside (`upper`, `join`, `format`, …).
- `.tftpl` is the conventional extension (editors highlight it). Keep templates in a `templates/` folder.
- Maps are iterated in **key order** (alphabetical), lists in their own order.

### Why not `file()`?

`file(path)` reads a file *as is*, without rendering anything. Use it for static content (and for data files: Quest 3.8). Use `templatefile()` when the file has blanks to fill.

<div class="compare">

🦀 **Rust:** an `askama`/`tera` template rendered with a context struct: the template sees only the fields you hand it.
🔴 **Terraform:** `templatefile("x.tftpl", { … })` — the same idea, built in. The template is rendered while planning, so mistakes show up before anything is cast.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **"vars map does not contain key …"** — the template uses a variable you didn't pass. Every name in the template must be in the map.
- **Always use `path.module`.** `templatefile("templates/x.tftpl", …)` is relative to where *terraform is run*, not to the module — it breaks as soon as the module is used from elsewhere.
- **The trailing newline.** A file whose last line ends with a newline renders with that newline. Most editors add one; that's what you want here.
- **Templates must exist before planning.** `templatefile()` can't read a file that a resource creates during apply.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/03_runes_of_expression/02_scrolls_of_pattern`

Create `templates/bulletin.tftpl` and render it into `local_file.bulletin`. The Gatekeepers also render your template directly with other values, so it must not contain anything hard-coded.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `templatefile("${path.module}/templates/x.tftpl", { name = value, … })`
- in the template: `${name}` · `%{ for k, v in m ~}` · `%{ if c ~}` · functions OK · no `var.`/`local.`
- `file(path)` — read without rendering

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the template's skeleton</summary>

Three parts: a first line with `${station}` and `${sol}`, a `%{ for gas, value in readings ~}` … `%{ endfor ~}` loop with one line in its body, and a last line.

</details>
<details class="hint"><summary>Hint 2 — the call</summary>

```hcl
content = templatefile("${path.module}/templates/bulletin.tftpl", {
  station  = var.station
  sol      = ...
  readings = ...
})
```

</details>
