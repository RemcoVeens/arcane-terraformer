# 📜 Chapter 3 — Runes of Expression

> *"The atmosphere instruments never sleep. Pressure, dust, carbon, oxygen — a thousand numbers every sol, pouring into the colony like sand through a cracked dome. Numbers are not knowledge. Knowledge has a shape. Shaping it is your work now."*

Until now your rituals mostly *declared* things: this file, with this content. Real configurations spend half their lines *computing* the values they declare: a name built from three variables, a config file rendered from a template, a list of firewall rules filtered from a map, a JSON policy assembled from parts.

That computing is done with **expressions**: locals, string templates, conditionals, `for` expressions and a library of built-in functions. There are no loops with side effects and no mutation — every expression is a pure function of its inputs. If you liked iterator chains in Rust, you'll feel at home.

Most quests in this chapter are pure expressions: the Gatekeepers only need `terraform plan` to check them, and `terraform console` becomes your best friend.

| Quest | Topic |
|---|---|
| 3.0 | [The Mage's Shorthand — locals](00_shorthand.md) |
| 3.1 | [Woven Strings — templates, heredocs & directives](01_woven_strings.md) |
| 3.2 | [Scrolls of Pattern — `templatefile()`](02_scrolls_of_pattern.md) |
| 3.3 | [Forks in the Dust — conditionals & `null`](03_forks_in_the_dust.md) |
| 3.4 | [Sorting the Dust — collection functions](04_sorting_the_dust.md) |
| 3.5 | [The Sieve — `for` expressions & splat](05_the_sieve.md) |
| 3.6 | [Measuring the Air — string & number functions](06_measuring_the_air.md) |
| 3.7 | [The Scrying Pool — `terraform console` & type conversion](07_scrying_pool.md) |
| 3.8 | [Tongues of the Order — JSON & YAML](08_tongues_of_the_order.md) |
| 🏗️ | [Project: The Atmosphere Report](09_project_atmosphere_report.md) |
