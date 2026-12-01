# ⚔️ 8.1 — The Greenhouse

> *"A seed is not a plant. You can keep a thousand seeds in a jar; only when you put one in the soil does something grow. Docker calls the seed an image, and the plant a container."*

## ⚡ The Concept

### `docker_image` — the seed

```hcl
resource "docker_image" "nginx" {
  name         = "nginx:alpine"
  keep_locally = true
}
```

Creating this resource **pulls** the image (if it isn't there yet). Its exported attributes:

- `image_id` — the image's content ID, `sha256:…`. This is what containers should reference.
- `repo_digest` — `nginx@sha256:…`, the exact registry version that was pulled.

`keep_locally = true` means *unmaking the resource does not delete the image*. Without it, `terraform destroy` runs the equivalent of `docker rmi` — even if you had pulled that image yourself for something else — and the next apply downloads it again.

A **tag** like `nginx:alpine` moves over time; the image resource does *not* notice that by itself. Pin a precise tag (`nginx:1.27-alpine`) or a digest (`nginx@sha256:…`) when reproducibility matters; the provider's `pull_triggers` can force a re-pull when a digest you look up changes.

### `docker_container` — the plant

```hcl
resource "docker_container" "greenhouse" {
  name    = "tfmars-greenhouse"            # unique on this Docker host
  image   = docker_image.nginx.image_id    # a reference: dependency + replacement
  restart = "unless-stopped"
  env     = ["NGINX_ENTRYPOINT_QUIET_LOGS=1"]

  ports {
    internal = 80          # port inside the container
    external = 18081       # port on your machine
    ip       = "127.0.0.1" # only reachable from your machine
  }
}
```

- `image = docker_image.nginx.image_id`, not `"nginx:alpine"`: the reference orders the pull before the run, and when a new image is pulled, its ID changes and the container is **replaced** to run it.
- `env` is a list of `"KEY=value"` strings (the provider stores it as a set, so order doesn't matter).
- `ports` is a **nested block**, written once per published port. Without `ip`, Docker binds `0.0.0.0`: every network your machine is on can reach it. Bind to `127.0.0.1` unless you mean to share.
- Almost every container argument **forces replacement**: change `env` and the plan shows `-/+` — Docker can't edit a running container, so the Engine destroys it and creates a new one. Remember that when the container holds data (8.4).

<div class="compare">

🦀 **Rust:** a crate on crates.io is the image; `cargo run` makes a process from it. Many processes, one binary.
🔴 **Terraform:** `docker_image` is the binary on disk, `docker_container` is a running process of it. Many containers can share one image resource, and changing the binary means restarting (replacing) every process.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **"Conflict. The container name … is already in use"** — another container (maybe one you applied by hand, maybe a leftover) has that name. `docker ps -a | grep tfmars`, then `terraform destroy` in its folder (or `docker rm -f` if no state remembers it).
- **"port is already allocated"** — same thing for host ports. Two containers can listen on port 80 *inside*; only one can own host port 18081.
- **`image = "nginx:alpine"`** works, but loses the dependency and the automatic replacement on a new image.
- **Created ≠ ready.** The apply finishes when the container *started*. nginx may need another moment before it answers — next quest.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/08_living_planet/01_greenhouse`

Plant the seed and grow the greenhouse. Then see it with your own eyes: `terraform apply`, open <http://localhost:18081>, `docker ps`, `terraform state show docker_container.greenhouse` — then `terraform destroy` (before `just quest`, or the names collide!).

Bonus: change the `env` value, run `terraform plan`, and find the `# forces replacement` comment.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `docker_image`: `name`, `keep_locally` → `image_id`, `repo_digest`
- `docker_container`: `name`, `image`, `env = ["K=V"]`, `restart` (`no` · `on-failure` · `always` · `unless-stopped`)
- `ports { internal = 80  external = 18081  ip = "127.0.0.1" }` — one block per port
- `-/+ … # forces replacement` — Docker containers are mostly immutable
- `docker ps -a` · `docker logs NAME` · `docker inspect NAME`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the image</summary>

Two arguments, both given in the TODO. The resource type is `docker_image`, the name label `nginx`.

</details>
<details class="hint"><summary>Hint 2 — the container</summary>

```hcl
resource "docker_container" "greenhouse" {
  name    = "tfmars-greenhouse"
  image   = docker_image.nginx.image_id
  restart = "..."
  env     = ["..."]

  ports {
    # three arguments
  }
}
```

</details>
