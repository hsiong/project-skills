#!/bin/bash
# Opens a pull request from a branch that is already on GitHub.
# Usage: bash create_pr.sh [--repo owner/repo] [--head owner:branch] [--draft] <base> <title> <body.md>
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/../../scripts/github.sh"

REPOSITORY=""
HEAD=""
DRAFT=false
while [ $# -gt 0 ]; do
    case "$1" in
        --repo) [ $# -ge 2 ] || fail "--repo needs owner/repo"; REPOSITORY="$2"; shift 2 ;;
        --head) [ $# -ge 2 ] || fail "--head needs owner:branch or branch"; HEAD="$2"; shift 2 ;;
        --draft) DRAFT=true; shift ;;
        --*) fail "unknown option: $1" ;;
        *) break ;;
    esac
done
[ $# -eq 3 ] || fail "usage: create_pr.sh [--repo owner/repo] [--head owner:branch] [--draft] <base> <title> <body.md>"
BASE="$1"
TITLE="$2"
BODY="$3"
[ -n "$TITLE" ] || fail "the title is empty"
[ -s "$BODY" ] || fail "the description is missing or empty: $BODY"

load_github_settings
resolve_repository "$REPOSITORY"
API="https://api.github.com/repos/$REPO"
[ -n "$HEAD" ] || HEAD="$(git branch --show-current)"
[ -n "$HEAD" ] || fail "no current branch; pass --head"
case "$HEAD" in *:*) ;; *) HEAD="${REPO%%/*}:$HEAD" ;; esac
[ "$HEAD" != "${REPO%%/*}:$BASE" ] || fail "the head and base branches are the same"

QUERY="$(jq -rn --arg head "$HEAD" --arg base "$BASE" '"state=open&head=\($head | @uri)&base=\($base | @uri)"')"
github_api GET "$API/pulls?$QUERY"
[ "$HTTP_CODE" = "200" ] || fail_response "existing pull requests could not be checked"
EXISTING="$(printf '%s' "$RESPONSE" | jq -r '.[0].html_url // empty')"
[ -z "$EXISTING" ] || fail "this branch already has an open pull request: $EXISTING"

github_api POST "$API/pulls" -d "$(jq -n --arg title "$TITLE" --arg head "$HEAD" --arg base "$BASE" --rawfile body "$BODY" \
    --argjson draft "$DRAFT" '{title: $title, head: $head, base: $base, body: $body, draft: $draft}')"
[ "$HTTP_CODE" = "201" ] || fail_response "pull request not created. Is the branch pushed?"
echo "created: $(printf '%s' "$RESPONSE" | jq -r .html_url)"
