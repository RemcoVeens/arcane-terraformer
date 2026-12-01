#!/usr/bin/env bash
# 🔍 The Oracle of Quest 3.7 — reads your answers.txt. Don't edit me.
# (The true answers are stored as checksums: the pool is the only place to find them.)
set -u
[ -f answers.txt ] || { echo "✗ answers.txt is gone. Restore it with: git checkout answers.txt"; exit 1; }

normalize() {  # drop whitespace and quotes, lowercase, forgive trailing commas
  tr -d ' \t\r"' | tr '[:upper:]' '[:lower:]' | sed 's/,\]/]/g; s/,)/)/g'
}

hints=(
  ""
  "count the names after turning the list into a set: length(toset(...))."
  "a set of strings has no order of its own — the Engine keeps it sorted. Which name comes first?"
  "tonumber(\"598.5\") is a number. sum() converts its strings for you — but only because it can."
  "type() describes a value. A literal like [\"a\", 1] is not a list: what is it?"
  "a map's values must all be one type. What did 953 and false have to become?"
)
want=(
  ""
  "4b227777d4dd1fc61c6f884f48641d02b4d121d3fd328cb08b5531fcacdabf8a"
  "7a648297cac66208889f6ed5a4fa8e43516414ba83e5c4d98d05e8599eede6b5"
  "1d234b0fe9253354bebf1a88ba68514cbcf72e2d853ba1ebfece4848e67730fe"
  "abe437e4d3c2edef9a3a1a3248380258ecdadafaea37761ca1d901630cf6679c"
  "8162690b99bb4fc7a5f2ca77a9d7fef2dd62ad4a99027acdb4c4274e497a6428"
)
ok=1
for i in 1 2 3 4 5; do
  line=$(grep -E "^[[:space:]]*$i[[:space:]]*=" answers.txt | head -1)
  ans=$(printf '%s' "${line#*=}" | normalize)
  if [ -z "$ans" ] || [ "$ans" = "?" ]; then
    echo "✗ Question $i is not answered yet."; ok=0; continue
  fi
  sum=$(printf '%s' "$ans" | sha256sum | cut -d' ' -f1)
  if [ "$sum" != "${want[$i]}" ]; then
    echo "✗ Question $i: the pool doesn't show \"$ans\". Hint: ${hints[$i]}"; ok=0
  fi
done
[ $ok = 1 ] && echo "The pool clears. You see what the Engine sees."
[ $ok = 1 ]
