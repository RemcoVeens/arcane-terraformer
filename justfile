# 🔴 Arcane Terraforming — run `just` to see all spells

default:
    @just --list

# Check your current quest; open the next one when it passes. `just quest 2 3` checks quest 2.3
quest *args:
    @scripts/quest.sh {{ args }}

# Re-check your current quest every time you save a file
watch:
    #!/usr/bin/env bash
    last=""
    while true; do
        now=$(find quests -name '*.tf' -o -name '*.tftest.hcl' -o -name '*.tftpl' -o -name '*.tfvars' -o -name '*.hcl' | grep -v -e '/.terraform/' -e '.terraform.lock.hcl' | xargs stat -c %Y 2>/dev/null | sort -n | tail -1)
        if [ "$now" != "$last" ]; then clear; scripts/quest.sh; last=$now; fi
        sleep 1
    done

# Open the book in your browser
book:
    mdbook serve book --open

# Show your XP and terraformer rank
rank:
    @scripts/rank.sh

# Re-check every quest you already solved
recheck:
    @scripts/quest.sh --recheck

# Open the current quest in Zed (its .tf files and the Gatekeepers)
edit:
    #!/usr/bin/env bash
    set -euo pipefail
    q=$(scripts/quest.sh --current)
    [ -n "$q" ] || { echo "Every quest is complete."; exit 0; }
    echo "⚔️  Opening $q"
    files=$(find "$q" -maxdepth 2 \( -name '*.tf' -o -name '*.tftest.hcl' -o -name '*.tftpl' -o -name '*.tfvars' \) -not -path '*/.terraform/*' | sort)
    # Focus main.tf, or the first file with a TODO if main.tf has none (e.g. chapter 7, where you write the tests).
    focus="$q/main.tf"
    if ! grep -q TODO "$focus" 2>/dev/null; then
        todo=$(grep -l TODO $files 2>/dev/null | head -1 || true)
        [ -n "$todo" ] && focus=$todo
    fi
    zed . $(echo "$files" | grep -vxF "$focus")
    # A second call activates the quest file, so its tab ends up in front.
    sleep 0.3
    zed "$focus"

# Cast a chapter project for real and look at what it made, e.g. `just play 1`
play chapter:
    #!/usr/bin/env bash
    set -euo pipefail
    export TF_PLUGIN_CACHE_DIR="${TF_PLUGIN_CACHE_DIR:-$HOME/.terraform.d/plugin-cache}"
    export TF_PLUGIN_CACHE_MAY_BREAK_DEPENDENCY_LOCK_FILE=true
    dir=$(ls -d quests/$(printf %02d {{ chapter }})_*/*_project_* | head -1)
    cd "$dir"
    terraform init -input=false >/dev/null
    args=(); [ -f play.tfvars ] && args+=(-var-file=play.tfvars)
    terraform apply -auto-approve "${args[@]}"
    [ -x play.sh ] && ./play.sh || true

# Unmake what `just play N` cast, e.g. `just unplay 1`
unplay chapter:
    #!/usr/bin/env bash
    set -euo pipefail
    dir=$(ls -d quests/$(printf %02d {{ chapter }})_*/*_project_* | head -1)
    cd "$dir"
    args=(); [ -f play.tfvars ] && args+=(-var-file=play.tfvars)
    terraform destroy -auto-approve "${args[@]}"

# Play the project of the chapter you're currently in
play-current:
    #!/usr/bin/env bash
    set -euo pipefail
    q=$(scripts/quest.sh --current)
    [ -n "$q" ] || q=$(ls -d quests/[0-9][0-9]_*/*_project_* | tail -1)
    chapter=$(basename "$(dirname "$q")")
    echo "🎮 Playing chapter $((10#${chapter:0:2}))"
    just play "$((10#${chapter:0:2}))"
