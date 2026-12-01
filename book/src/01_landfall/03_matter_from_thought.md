# ⚔️ 1.3 — Matter from Thought

> *"You write: there shall be a log. The Engine reads, and there is a log. Not because you made it — because you declared it."*

## ⚡ The Concept

### Resources

A **resource** block declares one infrastructure object that Terraform should create and then manage for its whole life.

```hcl
resource "local_file" "landing_log" {
  filename = "${path.module}/out/landing.log"
  content  = "Day 1.\n"
}
```

- `"local_file"` — the **resource type**, from the `local` provider.
- `"landing_log"` — the **local name**. It only means something inside this module.
- Together they form the **address**: `local_file.landing_log`. Unique within a module.
- The arguments are defined by the provider. The provider docs (registry.terraform.io → provider → resource) list them all: which are *required*, which *optional*, and which **attributes** are *exported* after creation.

### References

Every resource exposes its arguments and its exported attributes as `<type>.<name>.<attribute>`:

```hcl
resource "local_file" "notice" {
  filename = "${path.module}/out/notice.txt"
  content  = "See ${local_file.landing_log.filename}"   # a reference
}
```

A reference does two things: it gives you the value, **and** it tells the Engine that `notice` depends on `landing_log`, so `landing_log` must be created first. You never write the order yourself; the references form a graph and the Engine walks it.

### `path.module`

`path.module` is the folder of the current module. Use it for any file path, so the ritual works no matter where `terraform` is started from.

<div class="compare">

🦀 **Rust:** `let log = File::create("log.txt")?;` runs *now*, once, in order.
🔴 **Terraform:** `resource "local_file" "log" { … }` is a *declaration*. Running the ritual twice doesn't create two files: the second time the Engine sees it already exists, and does nothing.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Two labels.** `resource "local_file" "x"` — forget the name label and you get "Missing name for resource".
- **Strings with `\n`.** HCL strings understand escapes: `"line\n"` ends with a newline. The test checks for it.
- **Typing a path twice** instead of referencing it. It works until someone changes one of the two.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/01_landfall/03_matter_from_thought`

Declare `local_file.landing_log` and `local_file.notice`, where the notice *references* the log's filename. The Gatekeepers really create the files, but `terraform test` cleans up after itself. Want to see them? Run `terraform apply` yourself, look in `out/`, then `terraform destroy`.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `resource "<type>" "<name>" { arg = value }`
- Address: `<type>.<name>` · reference: `<type>.<name>.<attribute>`
- `"${path.module}/out/file.txt"` — paths relative to the module
- `local_file`: `filename`, `content`, `file_permission` → exports `id`, `content_sha256`, …

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — landing_log</summary>

```hcl
resource "local_file" "landing_log" {
  filename        = "..."
  content         = "..."
  file_permission = "0640"
}
```

</details>
<details class="hint"><summary>Hint 2 — notice</summary>

`content = "Log kept at ${local_file.landing_log.filename}"`

</details>
