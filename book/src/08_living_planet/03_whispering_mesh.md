# ⚔️ 8.3 — The Whispering Mesh

> *"Shout across the open plain and nobody hears your name. Inside the mesh, a whisper is enough — every dome knows every other dome by name."*

## ⚡ The Concept

### Networks and names

Every container joins Docker's default network, `bridge`, unless told otherwise. On it, containers get IP addresses but **no names**: `redis-cli -h memory` fails with *"Name does not resolve"*.

A **user-defined network** comes with Docker's built-in DNS: every container on it can reach every other one by **container name** and by any **alias** it has on that network.

```hcl
resource "docker_network" "mesh" {
  name     = "tfmars-mesh"
  internal = true          # no route to the outside world, no published ports
}

resource "docker_container" "memory" {
  name  = "tfmars-mesh-memory"
  image = docker_image.redis.image_id

  networks_advanced {
    name    = docker_network.mesh.id   # .name works too
    aliases = ["memory"]               # extra DNS names, on this network only
  }
}
```

- `networks_advanced` is a block, one per network the container joins. With at least one of them, the container no longer joins the default `bridge`.
- **Aliases** let the *service* name stay stable (`memory`, `db`, `cache`) while the container name carries prefixes and environments.
- `internal = true` makes a private network: perfect for a database nobody outside should reach. A container on *only* internal networks can't publish ports either.

This is the local version of what every cloud does with VPCs, subnets and private DNS zones.

### Hidden dependencies: `depends_on`

The probe in this quest talks to `memory` — but only inside a command string. The Engine can't see a reference to `docker_container.memory` there, so it might start both containers at the same time. When the dependency is real but invisible, declare it:

```hcl
depends_on = [docker_container.memory]
```

Use it sparingly: a real reference is always better, because it carries a value *and* the order.

### One-shot containers

Not every container is a service. This one runs a command, exits, and Terraform keeps what it printed:

```hcl
must_run = false   # it's supposed to stop — don't restart it
attach   = true    # wait until it finishes
logs     = true    # keep its output in the `container_logs` attribute
```

<div class="compare">

🦀 **Rust:** inside a module, items see each other by name; from the outside you only reach what is `pub`.
🔴 **Terraform + Docker:** inside a network, containers see each other by name; from the outside you only reach what is published with `ports`.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **The default `bridge` has no DNS.** Containers on it can't find each other by name — that's exactly this quest's starting point.
- **`internal = true` + `ports`**: a container that sits only on internal networks gets *no* published port — silently: the apply succeeds, `docker port` shows nothing. Give it a second, normal network if it must be reachable.
- **Aliases are per network.** An alias on network A doesn't resolve for a container on network B.
- **A network in use can't be deleted.** Terraform destroys containers before the network they reference, so let the graph know (reference the network, don't type its name).

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/08_living_planet/03_whispering_mesh`

Weave the mesh: a private network, the Redis container joined with the alias `memory`, and the probe joined too. When the probe's `container_logs` say `PONG`, the domes can hear each other.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `docker_network`: `name`, `internal`, `driver` (default `bridge`) → `id`
- `networks_advanced { name = docker_network.x.id  aliases = ["svc"] }` — one block per network
- `depends_on = [resource.addr]` — only for dependencies the Engine can't see
- one-shot: `must_run = false` · `attach = true` · `logs = true` → `container_logs`
- `docker network inspect tfmars-mesh` — who's on it

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the network</summary>

```hcl
resource "docker_network" "mesh" {
  name     = "..."
  internal = ...
}
```

</details>
<details class="hint"><summary>Hint 2 — joining it</summary>

Inside each container, a nested block:

```hcl
networks_advanced {
  name = docker_network.mesh.id
}
```

Only `memory` needs `aliases = ["memory"]` — it's the one being called by that name.

</details>
