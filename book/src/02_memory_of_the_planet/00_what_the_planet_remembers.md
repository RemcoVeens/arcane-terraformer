# ⚔️ 2.0 — What the Planet Remembers

> *"The Engine has no eyes for the planet, only for its memory. Lose the memory, and the Engine believes the planet is empty."*

## ⚡ The Concept

### State: the link between code and reality

Your configuration says *what should exist*. The real world holds *what does exist*. **State** is the third piece: for every resource address in your configuration, which real object it is bound to, and what the Engine last knew about it.

```
local_file.charter   ──state──▶   ./out/charter.txt   (id = 2f1c…, content_sha256 = …)
```

Without that binding, Terraform couldn't know that `local_file.charter` *is* `./out/charter.txt` and would try to create it again. Every `plan` does three things:

1. **Refresh**: ask the provider for the current reality of everything in state.
2. **Diff**: compare that with the configuration.
3. **Propose**: create what's missing, update or replace what differs, destroy what's in state but no longer in the config.

That last rule is the whole reason this chapter exists: **anything in state that is not in your configuration gets destroyed.** Rename a resource and, from the Engine's point of view, the old one vanished and a new one appeared.

### What's inside

By default the state lives in `terraform.tfstate`, a JSON file next to your ritual (in real teams it lives in a remote *backend*, e.g. an S3 bucket with locking. That's Chapter 6). Look inside once; then never edit it by hand:

```json
{
  "version": 4,
  "serial": 3,                        // bumps on every change
  "lineage": "b571…",                 // identity of this state's history
  "resources": [
    { "mode": "managed", "type": "random_id", "name": "seed",
      "instances": [ { "attributes": { "hex": "9f3a…", "b64_url": "nzr…", … } } ] }
  ]
}
```

### Reading it properly

| Command | What it shows |
|---|---|
| `terraform state list` | every address in state, one per line |
| `terraform state show ADDR` | one resource, all attributes, HCL-like; **sensitive values are hidden** |
| `terraform show` | the whole state, human readable |
| `terraform show -json` | the whole state as JSON: built for `jq` and scripts |
| `terraform console` | evaluate expressions *against the state*: `random_id.seed.hex` |

```bash
terraform show -json | jq '.values.root_module.resources[] | {address, values}'
terraform show -json | jq -r '.values.root_module.resources[] | select(.address == "random_id.seed") | .values.hex'
```

### State holds secrets in plain text

`sensitive = true` and `(sensitive value)` only hide things *on screen*. The state file stores every attribute in full: passwords, private keys, tokens. Whoever can read the state can read your secrets. That's why real backends are encrypted and access-controlled, and why state never goes into git.

<div class="compare">

🦀 **Rust:** `Cargo.lock` + `target/` are derived; delete them and `cargo build` rebuilds everything, harmlessly.
🔴 **Terraform:** `terraform.tfstate` is **not** derived. It is the only record of *which* real objects you own. Delete it and the Engine believes the planet is empty: the next apply tries to create everything again (and collides with what already exists), and the old objects are orphaned forever.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Never commit state to git.** It contains secrets, and two people applying from two copies will overwrite each other's memory.
- **Never edit it by hand.** Use the `terraform state` commands (quest 2.8) or, better, `moved`/`removed`/`import` blocks (2.6, 2.7).
- **`state show` hides sensitive values; the file doesn't.** Don't mistake the first for protection.
- **`terraform test` has its own state**, in memory, and throws it away afterwards. Your `terraform.tfstate` is only touched by *your* `apply`.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/02_memory_of_the_planet/00_what_the_planet_remembers`

Cast the ritual, then read its memory. Write `memory.txt` with four answers: how many resources the planet remembers, the seed's `hex`, the charter's `content_sha256`, and the vault password, which `state show` refuses to show you. The Oracle compares your answers with the real state.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `terraform state list` · `terraform state show ADDR`
- `terraform show` · `terraform show -json | jq …`
- `echo 'random_id.seed.hex' | terraform console`
- `.values.root_module.resources[] | select(.address == "X") | .values.attr`
- Anything in state but not in config → **destroyed** on the next apply

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — counting</summary>

`terraform state list | wc -l`

</details>
<details class="hint"><summary>Hint 2 — the visible attributes</summary>

`terraform state show random_id.seed` lists `hex`; `terraform state show local_file.charter` lists `content_sha256`.

</details>
<details class="hint"><summary>Hint 3 — the secret</summary>

```bash
terraform show -json | jq -r '.values.root_module.resources[] | select(.address == "random_password.vault") | .values.???'
```

Which attribute of `random_password` holds the password? (Or: `nonsensitive(...)` in `terraform console`.)

</details>
