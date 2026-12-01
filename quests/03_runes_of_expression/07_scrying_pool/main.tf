# ⚔️ Quest 3.7 — The Scrying Pool
# 📖 Read: book/src/03_runes_of_expression/07_scrying_pool.md
#
# No ritual to write this time. The pool below holds the colony's oddest
# records. Gaze into it with the console and answer the five questions in
# answers.txt.
#
#   cd quests/03_runes_of_expression/07_scrying_pool
#   terraform console
#   > local.crew_log
#   > toset(local.crew_log)
#   > type(local.mystery)
#   (Ctrl-D or `exit` to leave)
#
# Don't change the pool: the answers are about exactly this data.

terraform {
  required_version = ">= 1.7"
}

locals {
  crew_log      = ["Noor", "Ilya", "Tomas", "Ilya", "Sana", "Noor", "Ilya"]
  raw_pressures = ["610", "598.5", "622", "604.5"]
  mystery       = ["dust", 42, true]
  mixed         = { co2 = 953, note = "steady", alarm = false }
}
