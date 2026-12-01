#!/usr/bin/env bash
set -euo pipefail
url=$(terraform output -raw url)
cache=$(terraform output -raw cache_address); cache=${cache%:*}
echo
echo "🌐 The Colony Stack is alive at ${url}"
echo
curl -fsS "$url" | sed -e 's/<[^>]*>//g' -e '/^[[:space:]]*$/d' -e 's/^[[:space:]]*/   /' | grep -v '{' || true
echo
visits=$(docker exec "$cache" redis-cli -a "$(terraform output -raw cache_password)" --no-auth-warning INCR colony:visits)
echo "🧠 ${cache} remembers ${visits} visit(s). It lives on a volume: play again and the count goes on."
echo "   Open ${url} in your browser. When you're done: just unplay 8"
