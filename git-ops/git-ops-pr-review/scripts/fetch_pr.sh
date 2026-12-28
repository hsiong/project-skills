#!/bin/bash
# Saves everything needed to review a pull request. Reads only; nothing on GitHub changes.
# Usage: bash fetch_pr.sh [--repo owner/repo] <number> <new or empty folder>
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/../../scripts/github.sh"
. "$(cd "$(dirname "$0")" && pwd)/pr_state.sh"

REPOSITORY=""
if [ "${1:-}" = "--repo" ]; then
    [ $# -ge 2 ] || fail "--repo needs owner/repo"
    REPOSITORY="$2"
    shift 2
fi
[ $# -eq 2 ] || fail "usage: fetch_pr.sh [--repo owner/repo] <number> <folder>"
NUMBER="$1"
OUT="$2"
mkdir -p "$OUT"
[ -z "$(ls -A "$OUT")" ] || fail "the folder is not empty: $OUT"

load_github_settings
resolve_repository "$REPOSITORY"
load_pull_request "$NUMBER"
printf '%s' "$PULL" > "$OUT/pull.json"

# save_all <name> <url>: follows every page, so long pull requests are not cut off.
save_all() {
    local page=1 count
    echo "[]" > "$OUT/$1.json"
    while :; do
        github_api GET "$2?per_page=100&page=$page"
        [ "$HTTP_CODE" = "200" ] || fail_response "$1 could not be read"
        count="$(printf '%s' "$RESPONSE" | jq length)"
        printf '%s' "$RESPONSE" | jq -s '.[0] + .[1]' "$OUT/$1.json" - > "$OUT/$1.tmp"
        mv "$OUT/$1.tmp" "$OUT/$1.json"
        [ "$count" -eq 100 ] || break
        page=$((page + 1))
    done
}
save_all files "$API/pulls/$NUMBER/files"
save_all commits "$API/pulls/$NUMBER/commits"
save_all reviews "$API/pulls/$NUMBER/reviews"
save_all line-comments "$API/pulls/$NUMBER/comments"
save_all comments "$API/issues/$NUMBER/comments"

github_api GET "$API/pulls/$NUMBER" -H "Accept: application/vnd.github.diff"
[ "$HTTP_CODE" = "200" ] || fail_response "the diff could not be read"
printf '%s\n' "$RESPONSE" > "$OUT/changes.diff"
load_checks

printf '%s' "$PULL" | jq -r '"#\(.number) \(.title)\nauthor: \(.user.login) (\(.author_association))\nstate: \(.state)\(if .draft then ", draft" else "" end)\nfrom: \(.head.label) \(.head.sha)\ninto: \(.base.label) \(.base.sha)\nmergeable: \(.mergeable) (\(.mergeable_state))\nsize: +\(.additions) -\(.deletions) in \(.changed_files) files"'
echo "checks: $CHECKS_TEXT"
jq -r '.[] | "  \(.status) \(.filename) +\(.additions) -\(.deletions)\(if .patch then "" else "  (no text diff: read this file separately)" end)"' "$OUT/files.json"
echo "saved: $OUT"
