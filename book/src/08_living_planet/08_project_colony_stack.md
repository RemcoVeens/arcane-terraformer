# 🏗️ Project 8.8 — The Colony Stack

> *"Light in the domes. A page that tells the Order who lives here. A memory that remembers every visitor, even after the domes are rebuilt. Write it once — and the Engine will raise it on any world with a Docker daemon."*

This project uses everything from Chapter 8, plus `dynamic` blocks (Chapter 4), modules (Chapter 5) and `templatefile` (Chapter 3). One new idea:

### `dynamic` blocks for optional nested blocks

A module input that may be `null` — "publish this port, or nothing" — becomes zero or one nested block:

```hcl
dynamic "ports" {
  for_each = var.port == null ? [] : [var.port]
  content {
    internal = ports.value.internal
    # …
  }
}
```

The same trick works for `mounts`; for `upload`, iterate over the `files` map directly (`upload.key` is the path, `upload.value` the content).

## 📐 Specification

**`modules/station/`** — one long-running container. `variables.tf` is given: `name`, `image_id`, `network`, `command` (default `null`), `port` (object `internal`/`external`, default `null`), `files` (map path → content, default `{}`), `volume` (object `name`/`target`, default `null`).

- `main.tf`: `docker_container.this` with `name`, `image`, `command`, `restart = "unless-stopped"`; joins `var.network`; a `ports` block on `127.0.0.1` only when `port` is set; one `upload` block per file; a `mounts` block (`type = "volume"`) only when `volume` is set.
- `outputs.tf`: `name`, `id`, and `url` = `http://<ip>:<external>` of the published port, or `null` without one.

**`main.tf`** (root) — `variables.tf` is given: `prefix` (default `tfmars-colony`), `colony_name`, `crew` (list of names), `web_port` (default `18088`).

| Resource | Details |
|---|---|
| `docker_network.colony` | named `<prefix>-net` |
| `docker_image.nginx`, `docker_image.redis` | `nginx:alpine`, `redis:alpine`, both `keep_locally` |
| `docker_volume.cache` | named `<prefix>-cache-data` |
| `random_password.cache` | 24 characters, no special characters |
| `module.cache` | station `<prefix>-cache`, redis, command `redis-server --appendonly yes --requirepass <password>`, the volume at `/data`, **no port** |
| `module.web` | station `<prefix>-web`, nginx, port 80 → `var.web_port`, one file: `/usr/share/nginx/html/index.html` rendered from `templates/index.html.tftpl` with `colony`, `crew` and `cache` (the cache station's name) |
| `terraform_data.smoke_test` | replaced with the web container; `local-exec` in `path.module`: `mkdir -p out && curl -fsS --retry 10 --retry-all-errors --retry-delay 1 -o out/smoke.html <web url>` |

**`outputs.tf`** — `url` (the web station's url), `cache_address` (`<cache name>:6379`), `cache_password` (sensitive), `network` (the network's name).

The Gatekeepers bring the whole stack up under their own prefix and port, check the page curl fetched, and then send a probe container onto your network that logs in to the cache *by name, with the password*, and expects `PONG`.

## 🎯 Your Quest

<div class="quest">

🏗️ **Project:** `quests/08_living_planet/08_project_colony_stack`

Build the stack. When the Gatekeepers bow, bring the colony to life:

```bash
just play 8      # apply with play.tfvars, curl the page, count a visit in the cache
just unplay 8    # destroy it all again
```

Open the URL in your browser. Add yourself to the crew in `play.tfvars` and `just play 8` again: the plan replaces the web container (and its smoke test) but not the cache — and the visit counter keeps counting, because it lives on the volume.

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the order of work</summary>

Start with the module (it's small), then the root resources top to bottom, then outputs. Run `terraform validate` after each step: it catches the typos long before the Gatekeepers do.

</details>
<details class="hint"><summary>Hint 2 — module inputs</summary>

Objects are written inline:

```hcl
module "cache" {
  source   = "./modules/station"
  name     = "${var.prefix}-cache"
  # …
  volume = {
    name   = docker_volume.cache.name
    target = "/data"
  }
}
```

</details>
<details class="hint"><summary>Hint 3 — the url output</summary>

Inside the module: `var.port == null ? null : "http://${…ports[0].ip}:${…ports[0].external}"`. The condition looks at the *input*, not at `ports` — that way it's known even before the container exists.

</details>
