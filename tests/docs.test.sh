#!/bin/sh
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
status=0
links=$(mktemp)
trap 'rm -f "$links"' EXIT

for file in $(find "$root" -name '*.md' -not -path '*/.git/*'); do
  dir=$(dirname "$file")
  grep -o ']([^)]*)' "$file" | sed 's/^](//; s/)$//' > "$links" || true
  while IFS= read -r link; do
    case $link in
      ''|http*|mailto:*|'#'*) continue ;;
    esac
    target=${link%%#*}
    if [ ! -e "$dir/$target" ]; then
      echo "broken link in ${file#"$root"/}: $link"
      status=1
    fi
  done < "$links"
done

if ! grep -q '^name: conductor$' "$root/skills/conductor/SKILL.md"; then
  echo "skills/conductor/SKILL.md: frontmatter name must be conductor"
  status=1
fi

[ "$status" -eq 0 ] && echo "docs checks passed"
exit "$status"
