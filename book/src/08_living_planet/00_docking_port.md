# ⚔️ 8.0 — The Docking Port

> *"Every familiar so far came from the Order's own kennels. The one you need now was bred by a guild of outsiders. It will serve you just as well — once you say its full name, and tell it where the work is."*

## ⚡ The Concept

### Providers that aren't HashiCorp's

`required_providers` maps a **local name** (`docker`) to a **source address** `[hostname/]namespace/type`:

```hcl
terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"   # registry.terraform.io/kreuzwerker/docker
      version = "~> 4.0"
    }
  }
}
```

Leave out `source` and Terraform assumes `hashicorp/<name>`. That worked for `local` and `random`; for `docker` it means *hashicorp/docker*, which doesn't exist. The registry is helpful about it ("Did you intend to use kreuzwerker/docker?"), but only if you read the message. At work you'll meet `integrations/github`, `cloudflare/cloudflare`, `datadog/datadog`, … — always with an explicit `source`.

And: **every module** that uses a provider declares it in its own `required_providers`, with the same source. A child module that forgets it quietly asks for `hashicorp/docker` again.

### The provider block: *where* and *as whom*

Resources say *what* should exist. The **provider block** configures the plugin itself: which endpoint, which credentials, which region.

```hcl
provider "docker" {
  host = "unix:///var/run/docker.sock"
}
```

- It has no labels except the provider's local name, and it creates nothing.
- Leave it out (or leave it empty, `provider "docker" {}`) and the provider uses its defaults. For docker: the `DOCKER_HOST` environment variable, else the local socket. For AWS: `AWS_PROFILE`, `AWS_REGION`, … Most providers read environment variables, which is how CI pipelines inject credentials without writing them down.
- Its arguments may use variables and locals, but **not** attributes of resources in the same configuration that are only known after apply: the Engine needs the provider configured before it can plan anything.
- Docker v4 also understands `host = "ssh://mage@outpost.example"` (a remote daemon over SSH) and `context = "…"` (a named `docker context`).

### Two of the same: `alias`

One provider, two configurations — two regions, two accounts, two Docker hosts:

```hcl
provider "docker" {}                      # the default configuration

provider "docker" {
  alias = "outpost"
  host  = "ssh://mage@outpost.example"
}

resource "docker_network" "far_away" {
  provider = docker.outpost               # pick a configuration per resource
  name     = "tfmars-outpost"
}

module "outpost_stack" {
  source    = "./modules/stack"
  providers = { docker = docker.outpost } # or hand it to a whole module
}
```

Without `provider = …`, a resource uses the default (un-aliased) configuration. Child modules shouldn't configure providers themselves; they receive them from the root.

<div class="compare">

🦀 **Rust:** `Cargo.toml` pins the crate; at runtime you still build a client: `let docker = Docker::connect_with_socket("/var/run/docker.sock", 120, API_DEFAULT_VERSION)?;` — and two hosts means two client values.
🔴 **Terraform:** `required_providers` pins the plugin; the `provider` block *is* the client constructor; `alias` gives you a second client value, and `provider = docker.outpost` picks which one a resource uses.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **"provider registry … does not have a provider named registry.terraform.io/hashicorp/docker"** — missing `source`. Fix it and run `terraform init` again.
- **"Cannot connect to the Docker daemon"** shows up at *plan* time, not at `init` or `validate`: those never contact the API. A green `validate` doesn't prove your credentials work.
- **Credentials in the provider block** end up in git. Use environment variables or a variable fed from a secret store — never a literal token.
- **"permission denied … docker.sock"**: your user isn't in the `docker` group. That's a Docker problem, not a Terraform one: `docker ps` fails too.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/08_living_planet/00_docking_port`

Two mistakes stand between you and a Docker network: the provider's address, and the daemon it points at. Fix them one at a time and watch at which gate each one shows up. Then look at your work: `docker network ls | grep tfmars` — empty again, because `terraform test` unmakes what it made.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `required_providers { docker = { source = "kreuzwerker/docker", version = "~> 4.0" } }`
- `provider "docker" { host = "unix:///var/run/docker.sock" }` — or `ssh://user@host`, or nothing (`DOCKER_HOST`)
- `provider "x" { alias = "b" … }` · `provider = x.b` · `providers = { x = x.b }` on a module
- `terraform providers` — which modules require which providers
- `docker context ls` — where your daemon lives

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the init error</summary>

Read the last lines of the error: the registry already guessed what you meant. The `docker = { … }` entry needs a second argument next to `version`.

</details>
<details class="hint"><summary>Hint 2 — the test error</summary>

`tcp://localhost:2375` is Docker's old unencrypted TCP port, usually disabled (and for good reason). Your daemon listens on a Unix socket: `host = "unix:///var/run/docker.sock"`. (Deleting the `host` line works too: the default is the same socket.)

</details>
