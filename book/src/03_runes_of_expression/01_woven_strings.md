# ⚔️ 3.1 — Woven Strings

> *"A string is a thread. Pull values into it with `${ }`, tie knots of logic into it with `%{ }`, and trim the loose ends with `~`."*

## ⚡ The Concept

### Interpolation

Every double-quoted string in HCL is a **template**. `${ expr }` inserts the value of any expression:

```hcl
"Station ${var.station} has ${length(var.gases)} gases"
```

Numbers and bools are converted to strings for you. Lists and maps are not — `"${var.gases}"` is an error (use `join()`, Quest 3.6).

### Heredocs

For multi-line text, use a **heredoc**:

```hcl
value = <<-EOT
  Atmosphere watch
    station: ${var.station}
EOT
```

- `<<EOT … EOT` keeps every character literally, including indentation.
- `<<-EOT … EOT` (with the dash) removes the **common leading indentation** of all lines, so the text can be indented along with your code. Relative indentation survives: above, `station` keeps its two extra spaces.
- `EOT` is just a convention; any identifier works (`EOF`, `JSON`, …). The closing marker must be alone on its line.
- A heredoc always ends with a newline after its last line.

### Directives: `%{if}` and `%{for}`

Templates can also contain logic:

```hcl
"Status: %{if var.alarm}ALARM%{else}calm%{endif}"

<<EOT
%{for g in var.gases}
- ${g}
%{endfor}
EOT
```

`%{for x in list}…%{endfor}` repeats its body for each element (`%{for k, v in map}` for maps); `%{if cond}…%{else}…%{endif}` chooses. Directives can nest.

### Strip markers: `~`

The heredoc above produces blank lines: the newline after `%{for …}` and the one after `%{endfor}` are part of the text. A `~` at the inner edge of a `%{ }` or `${ }` **strips all whitespace (including newlines) on that side**:

```hcl
<<EOT
Gases:
%{for g in var.gases~}
  - ${g}
%{endfor~}
Done.
EOT
```

→ `"Gases:\n  - CO2\n  - N2\nDone.\n"`. The usual pattern: put each directive on its own line and end it with `~}`.

<div class="compare">

🦀 **Rust:** `format!("Station {}", station)` and `gases.iter().map(|g| format!("  - {g}\n")).collect::<String>()`.
🔴 **Terraform:** `"Station ${var.station}"` and `%{for g in var.gases~}  - ${g}…%{endfor~}` — the loop lives *inside* the string.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **`<<-` and `~` don't mix well.** In an indented heredoc, a line that comes right after a `~}` is no longer at the "start of a line" when the indentation is removed — so its indentation stays, and you get mysteriously over-indented lines. If a heredoc needs directives with strip markers, use the flush form `<<EOT` (text starts at column 0), or better: a template file (next quest).
- **Escapes:** `$${` gives a literal `${`, `%%{` a literal `%{`. In quoted strings `\n` is a newline; in heredocs you just write a real line break.
- **`terraform fmt` normalises directives:** in `.tf` files it rewrites `%{ for x in y ~}` as `%{for x in y~}`. Same meaning.
- **Directives only live inside strings.** `value = %{if …}` is an error; for a value that depends on a condition, use a conditional expression (Quest 3.3).

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/03_runes_of_expression/01_woven_strings`

Write `header` as an indented heredoc and `status` with an inline `%{if}`. Then fix `manifest`: its directives are right, but `<<-` and `~` are fighting. The Gatekeepers compare exactly and show you the JSON-encoded result, so every `\n` and space is visible. Run `terraform plan` to look at your outputs as you go.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `"${expr}"` interpolate · `$${` literal
- `<<EOT` literal heredoc · `<<-EOT` indented heredoc
- `%{if c}…%{else}…%{endif}` · `%{for x in xs}…%{endfor}` · `%{for k, v in m}`
- `~` strips whitespace & newlines on its side: `%{for x in xs~}` · `%{~endfor}`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — header</summary>

Indent the lines of the heredoc evenly (4 spaces, say), and indent the `station:` and `gases:` lines 2 more. `<<-` removes the common part. `${length(var.gases)}` gives the count.

</details>
<details class="hint"><summary>Hint 2 — status</summary>

The whole value is one quoted string: `"Status: %{if …}…%{else}…%{endif}"`.

</details>
<details class="hint"><summary>Hint 3 — manifest</summary>

Switch `<<-EOT` to `<<EOT`, and move every line of the heredoc — including the closing `EOT` — to column 0. Only the `  - ${g}` line keeps its two spaces.

</details>
