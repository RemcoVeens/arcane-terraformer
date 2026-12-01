# ⚔️ 3.8 — Tongues of the Order

> *"The calibration crew speaks JSON, the old dome mutters YAML, and the scribe who glues words together by hand speaks a dialect nobody can parse."*

## ⚡ The Concept

### Encoding: HCL values → text

```hcl
jsonencode({ station = "Jezero", gases = ["co2", "o2"] })
# → {"gases":["co2","o2"],"station":"Jezero"}

yamlencode({ station = "Jezero", gases = ["co2", "o2"] })
# → "gases":
#   - "co2"
#   - "o2"
#   "station": "Jezero"
```

At work you'll use these constantly: IAM policies, Kubernetes manifests, app config files, container definitions — every cloud API that wants a JSON document. Build the *value* in HCL, encode it at the last moment.

- Object keys come out **sorted**; JSON is compact (no spaces), YAML quotes its strings.
- Every special character is escaped correctly — quotes, backslashes, newlines, Unicode.
- Numbers stay numbers, bools stay bools, `null` becomes `null`.

### Decoding: text → HCL values

```hcl
locals {
  calibration = jsondecode(file("${path.module}/data/calibration.json"))
}
# local.calibration.gases.co2.offset → -1.5
```

`jsondecode` and `yamldecode` turn text into objects and tuples you can index, `for` over, and feed to every function. Combined with `file()` it's the standard way to keep **data** (lists of users, subnets, sensors) out of your `.tf` files. Decoded data has no declared type, so reach for `try()` when a field may be missing.

`keys()` works on decoded objects too: `keys(local.calibration.gases)` → `["co2", "o2"]`.

<div class="compare">

🦀 **Rust:** `serde_json::to_string(&value)` / `serde_json::from_str::<Value>(&text)` — and you'd never write `format!("{{\"motto\": \"{}\"}}", motto)`.
🔴 **Terraform:** `jsonencode(value)` / `jsondecode(text)`. And you should never write `"{\"motto\": \"${var.motto}\"}"` either.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **Hand-glued JSON breaks on the first quote.** `"{\"motto\": \"${var.motto}\"}"` with a motto containing `"` produces invalid JSON — and the error appears far away, in whatever reads it. Always `jsonencode`.
- **A heredoc full of JSON** (`<<EOT {"a": "${x}"} EOT`) is the same mistake in a nicer coat.
- **`file()` is relative to where Terraform runs** unless you use `path.module`.
- **Formatting differences cause diffs.** Pasting a pretty-printed JSON string into an argument that the API normalises shows a change on every plan. `jsonencode` gives one canonical form.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/03_runes_of_expression/08_tongues_of_the_order`

Decode `data/calibration.json`, build a `station_doc` object from it, and write it twice: as JSON (replacing the hand-glued string) and as YAML. A second Gatekeeper run tries a motto full of quotes, backslashes and newlines.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `jsonencode(v)` · `yamlencode(v)` — value → text, keys sorted
- `jsondecode(s)` · `yamldecode(s)` — text → value
- `file("${path.module}/data/x.json")`
- `keys(obj)` · `try(obj.maybe.missing, default)`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — reading the file</summary>

Two functions, one inside the other: `file(...)` reads the text, `jsondecode(...)` turns it into a value.

</details>
<details class="hint"><summary>Hint 2 — station_doc</summary>

```hcl
station_doc = {
  station     = local.calibration.station
  motto       = var.motto
  gases       = keys(...)
  maintainers = ...
}
```

</details>
<details class="hint"><summary>Hint 3 — the two files</summary>

`content = jsonencode(local.station_doc)` in `station_json`, and a new `local_file "station_yaml"` writing `out/station.yaml` with `yamlencode` of the same object.

</details>
