# ⚔️ 6.2 — The Council of Voices

> *"Seven voices answered the question at once. The Engine did not argue: it listened to them in a fixed order, and the last one spoke the truth."*

## ⚡ The Concept

### Precedence

A variable can get its value from many places at once. Terraform reads them in a fixed order, and **a later source overrides an earlier one**:

1. the `default` in the `variable` block
2. environment variables `TF_VAR_<name>`
3. `terraform.tfvars`
4. `terraform.tfvars.json`
5. `*.auto.tfvars` / `*.auto.tfvars.json`, in **alphabetical order** of file name
6. `-var` and `-var-file` on the command line, **in the order you type them**

```bash
terraform apply -var-file=prod.tfvars -var shift=dawn   # shift = dawn
terraform apply -var shift=dawn -var-file=prod.tfvars   # shift = whatever prod.tfvars says
```

In `terraform test`, a `variables { }` block in the test file beats all of these.

### `TF_VAR_`: answers from the environment

```bash
export TF_VAR_commander=Noor
TF_VAR_crew='["Ilya","Noor"]' terraform plan       # complex values: HCL syntax, quoted
```

This is the standard way to hand a **secret** to Terraform in CI: the pipeline's secret store puts `TF_VAR_db_password` in the environment, and it never touches a file. Note the surprise: the environment is the *weakest* voice after `default`. A `terraform.tfvars` that also sets `commander` wins.

### Outputs for scripts

`terraform output` is for humans. Scripts want:

```bash
terraform output -raw station           # one string, no quotes, no newline
terraform output -json                  # every output as JSON: {"name": {"value": …, "type": …, "sensitive": …}}
terraform output -json | jq -r '.domes.value'
```

`-json` also shows sensitive outputs in clear text — it's meant for machines, so be careful where you pipe it.

<div class="compare">

🦀 **Rust:** with clap, `#[arg(long, env = "COMMANDER", default_value = "Ilya")]` — the command line beats the environment, the environment beats the default.
🔴 **Terraform:** the same idea, with files in between: default < `TF_VAR_` < `terraform.tfvars` < `*.auto.tfvars` < `-var`/`-var-file`. The environment is weaker than every file.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **The environment loses to files.** `export TF_VAR_domes=5` does nothing if any `.tfvars` file sets `domes`. No warning.
- **Order on the command line matters.** The last `-var`/`-var-file` that mentions a variable wins.
- **A forgotten `export`** stays in your shell for hours. `env | grep TF_VAR_` when results look haunted.
- **`-json` and secrets.** `terraform output -json` prints sensitive values. Don't echo it in a CI log.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/06_many_worlds/02_council_of_voices`

The ritual is complete, and five files already answer its variables. The Gatekeepers check what the council decides with no flags at all — read them and predict before you run. Then cast it **once** so the planet remembers `world = "prod"`, `domes = 9`, `shift = "dawn"` and `commander = "Noor"`, without changing a single file. Finally save `terraform output -json` to `out/report.json`. The Oracle reads the state and your report.

</div>

## 📜 The Grimoire

<div class="grimoire">

- default < `TF_VAR_x` < `terraform.tfvars` < `*.auto.tfvars` (A→Z) < `-var`/`-var-file` (left → right)
- test files: `variables { }` beats everything
- `TF_VAR_list='["a","b"]'` · `TF_VAR_map='{k="v"}'`
- `terraform output -raw x` · `terraform output -json | jq -r '.x.value'`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — which voice for which value</summary>

`world = "prod"` and `domes = 9` are both in `prod.tfvars`, which is never read unless you name it. `dawn` is in no file at all. `commander` has no default and no file: the environment can say it.

</details>
<details class="hint"><summary>Hint 2 — the shape of the command</summary>

```bash
TF_VAR_commander=… terraform apply -var-file=… -var …=…
```

Mind the order of the last two.

</details>
<details class="hint"><summary>Hint 3 — the report</summary>

```bash
mkdir -p out
terraform output -json > out/report.json
```

</details>
