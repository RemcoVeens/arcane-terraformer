# ⚔️ 8.7 — Signposts to the Outposts

> *"An outpost nobody can find is a tomb. Raise a signpost at every one — and paint on it the road Docker actually built, not the road you asked for."*

## ⚡ The Concept

### Let the platform choose

Fixed host ports (`18081`, `18085`, …) collide: two copies of a stack, two developers on one machine, a test running next to a demo. Leave out `external` and Docker picks a free port:

```hcl
ports {
  internal = 80
  ip       = "127.0.0.1"
  # no external: Docker chooses
}
```

`external` is *optional and computed*: if you don't set it, the provider reads back what Docker chose. In the plan it's `(known after apply)`; after apply it's a number like `32771`. Clouds do this all the time: IP addresses, DNS names, IDs — you learn them after creation.

### Outputs that tell people where to go

So the URL can't be typed; it must be **built from what the provider reports**:

```hcl
output "url" {
  value = "http://${docker_container.this.ports[0].ip}:${docker_container.this.ports[0].external}"
}
```

`ports` is a list of blocks; `[0]` is the first one. Scripts read such outputs with `terraform output -raw url` (one value, no quotes) or `terraform output -json` (everything).

### A module per kind of thing

Every outpost is the same: one container, one message, one port. That's a module (Chapter 5), and `for_each` stamps out one instance per entry. The same pattern for the colony's domes:

```hcl
module "dome" {
  source   = "./modules/dome"
  for_each = var.domes             # map: key → size

  name     = "tfmars-dome-${each.key}"
  size     = each.value
  image_id = docker_image.base.image_id   # one image, pulled once, shared
}

output "dome_ids" {
  value = { for key, dome in module.dome : key => dome.id }
}
```

Note who does what: the **root** pulls the image and configures the provider; the **module** only declares `required_providers` and uses what it's given. Pulling the image inside the module would create one `docker_image` resource per instance, all managing the same image — and the first destroy would pull the rug out from under the others.

<div class="compare">

🦀 **Rust:** `TcpListener::bind("127.0.0.1:0")` lets the OS pick a port; `listener.local_addr()?` tells you which one you got.
🔴 **Terraform:** a `ports` block without `external` lets Docker pick; `ports[0].external` tells you which one you got — after apply.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Hard-coding what the platform computes.** `"http://localhost:18080"` is a lie the moment the port changes. Build it from attributes.
- **Shared resources inside a per-instance module** (the same image, the same network) — put them in the root and pass IDs in.
- **`module.outpost.url`** doesn't exist with `for_each`: `module.outpost` is a map of instances. Use `module.outpost["north"].url` or a `for` expression.
- **Ports Docker picked are not stable** across replacement: a new container may get a new port. Anything that needs a stable address needs a fixed one (or a DNS name in front).

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/08_living_planet/07_outposts`

Finish the module's `url` output, call the module for every outpost, and collect their signposts in one `urls` map.

Then visit them: `terraform apply`, `terraform output urls`, `curl "$(terraform output -json urls | jq -r .north)"`. `terraform destroy`.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `ports { internal = 80  ip = "127.0.0.1" }` → `ports[0].external` after apply
- `"http://${…ports[0].ip}:${…ports[0].external}"`
- `module "x" { for_each = …  source = "./modules/x" }` → `module.x["key"].output`
- `{ for k, m in module.x : k => m.url }`
- `terraform output -raw NAME` · `terraform output -json`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the module output</summary>

Inside the module the container is `docker_container.this`. Its first `ports` block has both `ip` and `external`.

</details>
<details class="hint"><summary>Hint 2 — the module call</summary>

Like the `module "dome"` example on this page: `source`, `for_each = var.outposts`, and the three inputs the module's variables ask for (`each.key`, `each.value`).

</details>
<details class="hint"><summary>Hint 3 — the urls map</summary>

`{ for key, outpost in module.outpost : key => outpost.??? }`

</details>
