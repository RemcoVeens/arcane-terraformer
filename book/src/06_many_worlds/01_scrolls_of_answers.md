# ⚔️ 6.1 — Scrolls of Answers

> *"A mage who must be asked the same question every morning writes the answer on a scroll, and pins it to the door."*

## ⚡ The Concept

### `.tfvars` files

A **variable definitions file** holds answers to a ritual's variables. It contains nothing but assignments, in HCL:

```hcl
# terraform.tfvars
colony_name = "Ares Prime"
crew        = ["Ilya", "Noor", "Tomas"]
landing_site = {
  name      = "Jezero"
  latitude  = 18.4
  longitude = 77.5
}
```

No `variable` keyword, no blocks, no expressions or references: only literal values. The variables must still be *declared* in the ritual (`variable "crew" { … }`); the file only *answers* them. An answer for a variable that doesn't exist gives a warning.

### Which files are read by themselves?

| File | Loaded |
|---|---|
| `terraform.tfvars`, `terraform.tfvars.json` | automatically |
| `anything.auto.tfvars`, `anything.auto.tfvars.json` | automatically, in alphabetical order |
| `anything-else.tfvars` | only with `-var-file=anything-else.tfvars` |

"Automatically" means: by `plan`, `apply`, `destroy`, `console` — **and by `terraform test`**. A Gatekeeper that sets no variables still sees the values from your `terraform.tfvars`. That's why the project folders in this course name their file `play.tfvars`: so `just play` can use it without the tests seeing it.

The `.json` flavour is handy when a script generates the answers: `{"colony_name": "Ares Prime", "crew": ["Ilya"]}`.

### At work

A typical layout:

- `terraform.tfvars` — values shared by every run of this folder (often *not* committed when it holds personal values; then the repository has a `terraform.tfvars.example`).
- `ci.auto.tfvars` — written by the CI pipeline just before `plan` (build number, image tag).
- `dev.tfvars`, `prod.tfvars` — one per environment, chosen explicitly with `-var-file`. More about this in the project.

<div class="compare">

🦀 **Rust:** `cargo` finds `.cargo/config.toml` by itself, but `--config other.toml` only when you ask.
🔴 **Terraform:** `terraform.tfvars` and `*.auto.tfvars` are found by themselves; any other `.tfvars` only with `-var-file`.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Secrets in `.tfvars` end up in git.** Passwords and tokens don't belong in a committed file. Use an environment variable (next quest), a secret store, or at least a git-ignored file.
- **Auto-loaded files are invisible.** Someone reading `terraform plan` can't see that `zz-hack.auto.tfvars` changed a value. Keep auto-loaded files few and obvious.
- **The tests read them too.** A `terraform.tfvars` with prod values silently changes what your tests check.
- **Declared, not defined.** A `.tfvars` file can't declare a new variable: without a `variable` block the value is ignored (with a warning).

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/06_many_worlds/01_scrolls_of_answers`

Four required variables, no defaults, and a Gatekeeper that passes no values. Write `terraform.tfvars` and `landing.auto.tfvars` so the Engine (and the Gatekeeper) can answer everything by itself. The Oracle checks which scroll holds which answer. Afterwards run `terraform plan` yourself: no questions asked.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `name = value` per line · lists `["a", "b"]` · objects `{ k = v }`
- auto: `terraform.tfvars(.json)`, `*.auto.tfvars(.json)` (alphabetical)
- explicit: `-var-file=prod.tfvars` (as many as you like)
- `terraform test` loads the auto files too

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — where</summary>

Both files go in the quest folder itself, next to `main.tf` — not in `tests/`.

</details>
<details class="hint"><summary>Hint 2 — the object</summary>

An object value in a `.tfvars` file is written exactly as in HCL:

```hcl
landing_site = { name = "…", latitude = 18.4, longitude = 77.5 }
```

</details>
