# 🏗️ Project 7.8 — A Tested Sigil

> *"The habitat sigil will be cast in a hundred colonies by mages you'll never meet. They will not read its code. They will trust its Gatekeepers. Make them worth that trust."*

This project uses everything from Chapter 7. The sigil — `modules/habitat` — is finished and correct. You write its full test suite, and it must catch **seven** mutants.

## 📐 Specification

### The sigil (`modules/habitat`, don't change it)

| Input | Type | Rule |
|---|---|---|
| `name` | string | 3–16 characters: lowercase letters, digits, dashes, starting with a letter |
| `crew` | list of `{ name, role }` | someone must have role `"commander"` |
| `oxygen_days` | number | 1 to 365 |

| Output | Value |
|---|---|
| `id` | `<name>-<random_id.suffix.hex>` (2 random bytes → 4 hex digits) |
| `commander` | the name of the first commander |
| `roles` | every role in the crew, sorted, each once (a `list(string)`) |
| `oxygen_kg` | `crew count × (oxygen_days + 1)` — one reserve day |
| `manifest_path` | the file `out/<id>.json` |
| `manifest` | that file's content, decoded: `{ id, crew, oxygen_kg }` |

The root `main.tf` calls the sigil once (for `just play 7`) and passes its outputs on. It requires Terraform 1.11, so your suite may use `override_during`.

### Your suite (`tests/sigil.tftest.hcl`)

The Oracle demands:

- at least **7** runs;
- a **`mock_provider`** somewhere (hint: the random suffix is much easier to assert on when *you* choose it);
- **`expect_failures`** for the guards — every guard tested on both sides of its edge;
- your suite passes on the true sigil, and fails on **every** mutant.

You decide how: test the module under glass (`module { source = "./modules/habitat" }`), test through the root, or both.

## 🎯 Your Quest

<div class="quest">

🏗️ **Project:** `quests/07_gatekeepers_craft/08_project_tested_sigil`

Write the suite. When every mutant is caught, cast the sigil for real:

```bash
just play 7      # apply with play.tfvars, show the habitat — and run your suite
just unplay 7    # destroy it again
```

Then go back to any module you wrote in Chapter 5, and give it Gatekeepers too. That's the habit this chapter is really about.

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — a plan for the suite</summary>

One run per behaviour: the numbers (id, oxygen, commander, roles), the manifest (needs apply: the file), the name rule (one refused), the commander rule (a crew without one), the day limit (365 accepted, 366 refused), and one run through the root. That's seven.

</details>
<details class="hint"><summary>Hint 2 — mocking the suffix</summary>

```hcl
mock_provider "random" {
  mock_resource "random_id" {
    defaults = {
      hex = "beef"
    }
  }
}
```

Now `id == "ares-prime-beef"`. In a plan run you'll also need `override_during = plan` — and remember the pitfall from 7.4 if you combine that with an apply run: give `id`, `b64_url`, `b64_std` and `dec` fixed values too.

</details>
<details class="hint"><summary>Hint 3 — the roles</summary>

`roles` is a `list(string)`, and `["botanist", "commander"]` is a tuple. Compare with `tolist(["botanist", "commander"])`. Use a crew where two colonists share a role, or you'll never catch a sigil that lists it twice.

</details>
