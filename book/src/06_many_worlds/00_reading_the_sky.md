# ⚔️ 6.0 — Reading the Sky

> *"The orbiter mapped every crater before you were born. You did not make that map, and you may not burn it. But you may read it."*

## ⚡ The Concept

### Data sources

A `resource` block says *"this thing must exist, and I own it"*. A `data` block says *"this thing already exists somewhere — look it up for me"*.

```hcl
data "local_file" "survey" {
  filename = "${path.module}/survey/sites.json"
}

locals {
  survey = jsondecode(data.local_file.survey.content)
}
```

- The address gets a `data.` prefix: `data.local_file.survey`. Its attributes are read like a resource's: `data.local_file.survey.content`.
- The arguments are the **query** (which file, which image, which network). The attributes are the **answer**.
- Data sources are read during **plan**, so their values are already known when you scry. (Unless the query depends on something that doesn't exist yet. Then the read is postponed to apply, and the plan shows `(known after apply)`.)
- The Engine stores the answer in state, but it never creates, changes or destroys the real thing. `terraform destroy` leaves it alone.

### At work

On a cloud you'll use data sources all the time, to find things that other people or other stacks made:

```hcl
data "aws_ami" "ubuntu" {               # the newest Ubuntu image, by filter
  most_recent = true
  owners      = ["099720109477"]        # Canonical
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

data "aws_vpc" "shared" {               # a network the platform team runs
  tags = { Name = "shared-vpc" }
}

resource "aws_instance" "web" {
  ami       = data.aws_ami.ubuntu.id
  subnet_id = …
}
```

Azure has `data "azurerm_resource_group"` and `data "azurerm_client_config"` (who am I logged in as?), GCP has `data "google_compute_zones"`. Every provider ships both resources and data sources; the registry docs list them in separate sections.

| | `resource` | `data` |
|---|---|---|
| Meaning | must exist, **I own it** | exists already, **look it up** |
| Address | `local_file.x` | `data.local_file.x` |
| Plan symbol | `+` `~` `-/+` `-` | `<=` read (only when postponed to apply) |
| On destroy | destroyed | forgotten, untouched |
| Not found | created | **error** |

<div class="compare">

🦀 **Rust:** an owned `T` is dropped when its owner goes away; a `&T` borrow only reads, and the value outlives it.
🔴 **Terraform:** a `resource` is owned (destroy drops it); a `data` source is a borrow: read-only, and the thing outlives your ritual.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Never "read" with a resource.** `resource "local_file"` pointed at someone else's file makes the Engine its owner: it overwrites the content, and on `destroy` it deletes it. Reading is what `data` is for.
- **A lookup that finds nothing is an error**, not an empty value. `data "aws_ami"` with a filter that matches no image fails the plan. That's usually what you want: better a failed plan than a server without an image.
- **Reading what you create in the same ritual** postpones the read to apply (and the plan is full of `(known after apply)`). Usually you should reference the resource directly instead.
- **`most_recent = true` drifts.** A new image is published, the data source returns a new ID, and your server is replaced at the next apply. Pin what matters.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/06_many_worlds/00_reading_the_sky`

The orbiter's findings are in `survey/sites.json`. Read them with a `data "local_file"`, decode the JSON, and write the landing orders. The first Gatekeeper only **plans**, and still expects the survey's values: data is read while scrying. The second applies, and checks the survey file is still there afterwards.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `data "TYPE" "NAME" { query arguments }` → `data.TYPE.NAME.attr`
- `data "local_file"` → `.content`, `.content_base64`, `.content_sha256`
- `jsondecode(string)` → HCL value · `jsonencode(value)` → string
- read at plan · stored in state · never created or destroyed
- cloud: `aws_ami`, `aws_vpc`, `azurerm_client_config`, `google_compute_zones`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the data block</summary>

Exactly like a resource, but with the keyword `data`, and only the query argument:

```hcl
data "local_file" "survey" {
  filename = "…"
}
```

</details>
<details class="hint"><summary>Hint 2 — the local</summary>

`jsondecode(data.local_file.survey.content)` turns the text into an object. Then `local.survey.recommended`, `local.survey.surveyed_by` and `local.survey.sites` are all there. `length()` counts the sites.

</details>
<details class="hint"><summary>Hint 3 — the orders</summary>

```hcl
content = "Land at ${local.survey.recommended}. Survey by ${…}.\n"
```

</details>
