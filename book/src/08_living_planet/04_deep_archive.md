# ⚔️ 8.4 — The Deep Archive

> *"Domes are rebuilt. Scribes are replaced. The archive beneath the rock remains — because nobody built it into a dome."*

## ⚡ The Concept

### Containers are cattle

A container's own filesystem (its *writable layer*) lives exactly as long as the container. And you saw in 8.1 that almost any change **replaces** a container. Put the colony's data in the container, change one environment variable, and the data is gone — no error, no warning, the plan only said `-/+`.

### `docker_volume` — storage with its own life

```hcl
resource "docker_volume" "archive" {
  name = "tfmars-archive"
}

resource "docker_container" "scribe" {
  # …
  mounts {
    type   = "volume"
    source = docker_volume.archive.name
    target = "/data"                 # where it appears inside the container
  }
}
```

The volume is a **separate resource** with its own lifecycle. When the scribe is replaced, the Engine destroys the old container and creates a new one — but the volume is untouched, because nothing about *it* changed. The new container mounts the same volume and finds everything the old one wrote.

Three kinds of `mounts`:

| `type` | `source` | use it for |
|---|---|---|
| `volume` | a volume name | data owned by the service: databases, uploads |
| `bind` | an absolute path on your machine (`abspath("${path.module}/site")`) | sharing files from the host: configs, dev code |
| `tmpfs` | — | scratch space in memory, gone at stop |

(You'll also meet an older `volumes { volume_name = …  container_path = … }` block in examples. It does the same job; `mounts` is the modern form.)

In the cloud this is the difference between an instance's root disk and an attached EBS volume / managed disk: one is replaced with the machine, the other isn't.

<div class="compare">

🦀 **Rust:** a `Vec` owned by a struct is dropped with the struct. Data that must outlive any one owner goes behind an `Arc`, and owners only hold a handle to it.
🔴 **Terraform:** the container's writable layer is dropped with the container. A `docker_volume` outlives any one container; containers only hold a mount of it.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **`terraform destroy` destroys volumes too** — they're resources like any other. For data that matters, add `lifecycle { prevent_destroy = true }` to the volume (Chapter 2), and keep backups anyway.
- **Bind mounts need absolute paths.** `source = "./site"` fails; `abspath("${path.module}/site")` works.
- **The `-/+` that eats data**: always read a plan's replacements before applying. A replaced container is a *new* container.
- **A volume in use can't be removed.** The graph handles it here (the container references the volume), but a container created outside Terraform can block a destroy.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/08_living_planet/04_deep_archive`

The Gatekeepers send two visitors. Between them, the scribe container is replaced. Give the archive a volume, so the second scribe still remembers the first visitor.

Try it by hand afterwards: `terraform apply`, then `terraform apply -var visitor=Noor` — watch the plan replace the scribe but not the volume, and read the `visitors` output. `docker volume ls`, then `terraform destroy`.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `docker_volume`: `name` → `mountpoint`
- `mounts { type = "volume"  source = docker_volume.x.name  target = "/data" }`
- `type = "bind"` + `source = abspath(...)` · `type = "tmpfs"`
- `lifecycle { prevent_destroy = true }` on volumes that hold real data
- `docker volume ls` · `docker volume inspect NAME`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the volume</summary>

A resource with only one argument: `name`.

</details>
<details class="hint"><summary>Hint 2 — the mount</summary>

A nested block inside the scribe, with three arguments:

```hcl
mounts {
  type   = "volume"
  source = docker_volume.archive.name
  target = "..."
}
```

</details>
