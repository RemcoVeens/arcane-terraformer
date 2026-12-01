# ⚔️ 7.7 — The Watchtower

> *"Gatekeepers who only stand guard when someone remembers to call them are no guard at all. Build them a tower, and let them watch every change that comes down the road."*

## ⚡ The Concept

At work, nobody runs `terraform apply` from a laptop on a hunch. Every change goes through a **pipeline** (GitHub Actions, GitLab CI, Azure DevOps, …) that runs the same checks, in the same order, on every pull request. The cheap checks come first, so a typo fails in two seconds instead of after a ten-minute integration test.

### The stages

```bash
terraform fmt -check -recursive        # 1. formatting — never rewrite files in CI, only check
terraform init -input=false            # 2. providers & modules (from the lock file)
terraform validate                     # 3. types, references — and the test files' structure
terraform test -filter=tests/unit.tftest.hcl   # 4. fast unit tests (plan + mocks)
terraform test                         # 5. all tests, integration included
terraform plan -input=false -var-file=ci.tfvars   # 6. the plan a reviewer reads
```

- **`-input=false`**: a pipeline has no keyboard. Without it, a missing variable makes Terraform wait for an answer forever.
- **`terraform validate`** also checks your `.tftest.hcl` files (a misspelled `command = plna`, an assert that refers to nothing). Skip that with `-no-tests`.
- **The plan stage** uses real values (`ci.tfvars`), which the tests don't. A wrong value there only shows up here. In a real pipeline the plan is saved (`-out=tfplan`), shown in the pull request, and applied after approval.

### Choosing which tests run

```bash
terraform test -filter=tests/unit.tftest.hcl     # only this file (repeat -filter for more)
terraform test -verbose                          # print every run's plan or state
terraform test -json                             # machine-readable, for tools
terraform test -junit-xml=report.xml             # a report most CI systems can display
```

`-filter` selects test **files**, not single runs. That's one more reason to split suites: `unit.tftest.hcl` (plan runs with mocks — seconds) and `integration.tftest.hcl` (apply runs against real providers — minutes, and at work: money).

### The wider watch

Terraform's own checks aren't the only ones a professional pipeline runs:

- **TFLint** — a linter: deprecated syntax, unused declarations, provider-specific mistakes (an AWS instance type that doesn't exist).
- **Checkov**, **Trivy** (formerly tfsec) — security & compliance scanners: public buckets, open security groups, unencrypted disks.
- **Policy as code** (OPA/Conftest, Sentinel in HCP Terraform) — the organisation's rules, run against the plan's JSON (`terraform show -json tfplan`).

<div class="compare">

🦀 **Rust:** `cargo fmt --check && cargo clippy -- -D warnings && cargo test --lib && cargo test` in CI.
🔴 **Terraform:** `fmt -check`, `validate` (plus TFLint as the clippy), `test -filter=…unit…`, `test`, `plan`.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **A script continues after a failure** unless told not to. Without `set -e`, a failing fmt check is printed and then ignored — and the script's exit code is that of its *last* command.
- **`fmt` without `-check` in CI** "fixes" the files in the pipeline's checkout and passes. Nobody's code got better.
- **Commit `.terraform.lock.hcl`.** The pipeline's `init` must install exactly the providers you tested with.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/07_gatekeepers_craft/07_watchtower`

The ritual and its two test files are correct. Write `ci.sh`, the six-stage pipeline above. The Oracle runs it on a fresh copy of the quest (it must pass), and on five bad changes — sloppy formatting, a typo, a bug only the unit tests see, one only the integration test sees, and a bad value in `ci.tfvars` (it must stop every one).

Then try `terraform test -verbose -filter=tests/unit.tftest.hcl` yourself and look at what a mocked plan looks like.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `set -euo pipefail` — stop at the first failure
- `fmt -check -recursive` → `init -input=false` → `validate` → `test -filter=…` → `test` → `plan -input=false -var-file=…`
- `terraform test -filter=FILE -verbose -json -junit-xml=FILE`
- `terraform validate -no-tests` skips the test files
- TFLint · Checkov / Trivy · OPA / Sentinel

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the script's shape</summary>

A shebang line, `set -euo pipefail`, then six lines, each one `terraform …` command. Nothing else needed.

</details>
<details class="hint"><summary>Hint 2 — it fails on the true ritual?</summary>

Run `./ci.sh` yourself in the quest folder and read where it stops. Did the plan forget `-var-file=ci.tfvars` (then `colony` has no value)?

</details>
<details class="hint"><summary>Hint 3 — a bad change got through?</summary>

Is `set -e` there? Does the unit-test stage use `-filter=tests/unit.tftest.hcl`, and is there *also* a `terraform test` without a filter?

</details>
