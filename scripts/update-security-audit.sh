#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
url=https://github.com/cloudflare/security-audit-skill.git
dest=dot_agents/skills/security-audit
ref=${1:-main}

changes=$(git status --porcelain --ignored --untracked-files=all -- "$dest")
if [[ -n $changes || -L $dest ]]; then
    echo "Resolve local changes in $dest before updating." >&2
    exit 1
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git init -q "$tmp/repo"
(
    cd "$tmp/repo"
    git fetch -q --no-tags --depth=1 -- "$url" "$ref"
    git rev-parse FETCH_HEAD > "$tmp/revision"
    git ls-tree -r FETCH_HEAD:skills/security-audit > "$tmp/files"
    mkdir "$tmp/skill"
    git show FETCH_HEAD:LICENSE > "$tmp/skill/LICENSE"

    # Only import plain files. Refuse names chezmoi could interpret as instructions.
    while read -r mode _ blob name; do
        if [[ ! $name =~ ^[a-zA-Z0-9][a-zA-Z0-9./-]*$ || $name == */.* ||
              $name == *.tmpl || $name == *.age || $name == *.asc ||
              $name == LICENSE || $name == UPSTREAM ]]; then
            echo "Review upstream path before importing: $name" >&2
            exit 1
        fi
        case "$mode" in
            100644) ;;
            100755) name="$(dirname "$name")/executable_$(basename "$name")" ;;
            *) echo "Unsupported file mode $mode for $name" >&2; exit 1 ;;
        esac
        mkdir -p "$tmp/skill/$(dirname "$name")"
        git cat-file blob "$blob" > "$tmp/skill/$name"
    done < "$tmp/files"
)

test -s "$tmp/skill/SKILL.md"
test -s "$tmp/skill/LICENSE"
printf '%s\n%s\n' "$url" "$(cat "$tmp/revision")" > "$tmp/skill/UPSTREAM"
rsync -ac --delete "$tmp/skill/" "$dest/"
echo "Updated $dest to $(cat "$tmp/revision"). Review the changes before applying."
