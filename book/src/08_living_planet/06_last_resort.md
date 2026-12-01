# ⚔️ 8.6 — The Last Resort

> *"There is a spell in the back of every grimoire, written in red ink: 'Do this yourself.' The Engine will cast it — blindly, once, and without remembering why. Every Terraformer knows it. Wise ones rarely use it."*

## ⚡ The Concept

### Provisioners

A **provisioner** runs a command as a side effect of creating (or destroying) a resource:

```hcl
resource "terraform_data" "announce" {
  triggers_replace = docker_container.api.id

  provisioner "local-exec" {
    working_dir = path.module
    command     = "mkdir -p out && echo 'api ${docker_container.api.name} is up' >> out/announcements.log"
  }
}
```

- `local-exec` runs on the machine running Terraform. (`remote-exec` and `file` run over SSH/WinRM on a server — rarely seen today.)
- It runs **once, when the resource is created**. Not on update, not on every apply. With `when = destroy` it runs before destruction instead.
- If the command fails, the apply fails and the resource is marked **tainted**: the next apply replaces it (and so runs the command again).

### `terraform_data`: a resource that does nothing

A provisioner needs a resource to hang on. `terraform_data` (built in, Terraform ≥ 1.4) is a resource that manages nothing at all; it exists to carry provisioners and values:

- `triggers_replace = <value>` — whenever this value changes, the resource is replaced… and its provisioners run again. Here: a new container → a new announcement.
- `input = <value>` → `output` — store a value in state and pass it on.

In older code you'll find `null_resource` from the `hashicorp/null` provider, with `triggers = { … }`. Same idea; `terraform_data` needs no provider.

### Why "last resort"?

Provisioners are Terraform's escape hatch, and HashiCorp's own docs call them a last resort:

- **Invisible to plan.** The plan shows the resource, not what the command will do.
- **Not declarative.** The Engine can't compare the command's effect with anything, can't detect drift, can't undo it.
- **Not idempotent by default**, and they only run at creation: change the script, and nothing happens.
- **They depend on the machine running Terraform** — is `curl` installed in the CI image?

Reach for something better first: a provider feature (the `healthcheck` + `wait` from 8.2), image or `cloud-init` configuration for servers, a proper configuration-management tool, or a `check` block (Chapter 7) for continuous assertions. Since Terraform 1.14, providers can also offer **actions**: declared, provider-implemented operations triggered around a resource's lifecycle. The docker provider v4 ships some, e.g. `docker_exec`:

```hcl
action "docker_exec" "warm_cache" {
  config {
    container = "tfmars-lastresort-web"
    command   = ["sh", "-c", "echo warm > /tmp/warm"]
  }
}
# …and in a resource: lifecycle { action_trigger { events = [after_create]  actions = [action.docker_exec.warm_cache] } }
```

Still: a smoke test that `curl`s a fresh service is a fair use of `local-exec` — it *checks* rather than *changes*, and does nothing the Engine should have modelled.

<div class="compare">

🦀 **Rust:** `build.rs` — arbitrary code during a build. Sometimes the only way, always a smell: Cargo can't reason about what it does, so it needs `cargo:rerun-if-changed` hints to know when to run it again.
🔴 **Terraform:** a provisioner is arbitrary code during an apply; `triggers_replace` is its `rerun-if-changed`.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Expecting it to re-run.** Editing the `command` changes nothing for an existing resource. `terraform apply -replace=terraform_data.smoke_test` forces it.
- **Paths.** `local-exec` runs in the directory you started `terraform` from. Set `working_dir = path.module`.
- **Racing a fresh service.** The container is "created" before nginx listens: `--retry` (or a healthcheck with `wait`) beats `sleep 5`.
- **Secrets on the command line** end up in logs. Pass them with `environment = { … }` in the provisioner instead.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/08_living_planet/06_last_resort`

Add the smoke test: a `terraform_data` that is replaced with the container, and `curl`s the page into `out/smoke.html`. The Gatekeepers read that file.

Then by hand: `terraform apply` twice — the second time, no smoke test. `terraform apply -replace=terraform_data.smoke_test` — there it is again. `terraform destroy`.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `resource "terraform_data" "x" { triggers_replace = …  input = … }` → `output`
- `provisioner "local-exec" { command  working_dir  environment  interpreter  when = destroy  on_failure = continue }`
- runs at create only · failure → tainted · `terraform apply -replace=ADDR`
- legacy: `null_resource` + `triggers = { … }`
- better: provider features · `check` blocks · actions (≥ 1.14)

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the resource</summary>

```hcl
resource "terraform_data" "smoke_test" {
  triggers_replace = docker_container.web.id

  provisioner "local-exec" {
    # two arguments
  }
}
```

</details>
<details class="hint"><summary>Hint 2 — the command</summary>

`command` is one string; put `${local.url}` at its end. `working_dir = path.module` makes `out/` land in the quest folder.

</details>
