#!/bin/bash
# Submits every Markdown draft in a folder as a GitHub issue.
# Usage: bash submit_issues.sh [owner/repo] [issue_dir]
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/../../scripts/github.sh"

ISSUE_DIR="${2:-docs/issue}"
load_github_settings
resolve_repository "${1:-}"
[ -d "$ISSUE_DIR" ] || fail "issue directory not found: $ISSUE_DIR"

FOUND=0
for file in "$ISSUE_DIR"/*.md; do
    [ -f "$file" ] || break
    FOUND=1
    # Written for both the macOS and the GNU versions of these tools.
    TITLE="$(sed -n '1s/^##* *//p' "$file")"
    BODY="$(awk 'NR == 1 && /^#/ {next} !started && /^[[:space:]]*$/ {next} {started = 1; print}' "$file")"
    [ -n "$TITLE" ] || TITLE="$(basename "$file" .md | tr '-' ' ')"

    github_api POST "https://api.github.com/repos/$REPO/issues" \
        -d "$(jq -n --arg title "$TITLE" --arg body "$BODY" '{title: $title, body: $body}')"
    [ "$HTTP_CODE" = "201" ] || fail_response "issue not created: $TITLE"
    echo "created: $TITLE"
    printf '%s\n' "$RESPONSE" | jq -r .html_url
    sleep 1
done
[ "$FOUND" -eq 1 ] || fail "no markdown issue files found in $ISSUE_DIR"
