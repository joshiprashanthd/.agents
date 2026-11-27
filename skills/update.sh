#!/usr/bin/env bash
# Refresh the skills copied from mattpocock/skills, JuliusBrussee/caveman and
# DietrichGebert/ponytail.
# Needs an authenticated `gh`. Re-fetches every file already in each skill
# folder and re-applies the local folder name as the skill `name:`.
set -euo pipefail

SKILLS_DIR="$(cd "$(dirname "$0")" && pwd)"

# local folder | upstream repo | upstream skill path
SKILLS="
mp-agent-writing|mattpocock/skills|skills/productivity/writing-for-agents
mp-code-review|mattpocock/skills|skills/engineering/code-review
mp-teach|mattpocock/skills|skills/productivity/teach
mp-wait-what|mattpocock/skills|skills/productivity/wait-what
cvm-commit|JuliusBrussee/caveman|skills/caveman-commit
cvm-explore|JuliusBrussee/caveman|skills/caveman-explore
cvm-review|JuliusBrussee/caveman|skills/caveman-review
pt|DietrichGebert/ponytail|skills/ponytail
pt-audit|DietrichGebert/ponytail|skills/ponytail-audit
pt-debt|DietrichGebert/ponytail|skills/ponytail-debt
pt-gain|DietrichGebert/ponytail|skills/ponytail-gain
pt-help|DietrichGebert/ponytail|skills/ponytail-help
pt-review|DietrichGebert/ponytail|skills/ponytail-review
"

update_file() {
    local repo=$1 upstream_path=$2 local_file=$3 skill_name=$4
    local tmp
    tmp="$(mktemp)"
    # A failed fetch must not clobber the local copy.
    if ! gh api -H "Accept: application/vnd.github.raw" \
        "repos/$repo/contents/$upstream_path" >"$tmp" 2>/dev/null; then
        echo "  skip (not upstream): $upstream_path"
        rm -f "$tmp"
        return
    fi
    if [[ "$(basename "$local_file")" == "SKILL.md" ]]; then
        # Folder name is the skill name, so the prefix survives updates.
        awk -v name="$skill_name" \
            '!done && /^name:/ {print "name: " name; done=1; next} 1' \
            "$tmp" >"$tmp.named"
        mv "$tmp.named" "$tmp"
    fi
    if cmp -s "$tmp" "$local_file"; then
        echo "  same:    $upstream_path"
        rm -f "$tmp"
    else
        mv "$tmp" "$local_file"
        echo "  updated: $upstream_path"
    fi
}

update_skill() {
    local name=$1 repo=$2 skill_path=$3
    local dir="$SKILLS_DIR/$name"
    echo "$name  <-  $repo/$skill_path"
    [[ -d "$dir" ]] || { echo "  skip (no local folder)"; return; }
    while IFS= read -r -d '' file; do
        update_file "$repo" "$skill_path/${file#"$dir"/}" "$file" "$name"
    done < <(find "$dir" -type f -print0)
}

while IFS='|' read -r name repo skill_path; do
    [[ -n "$name" ]] || continue
    update_skill "$name" "$repo" "$skill_path"
done <<<"$SKILLS"
