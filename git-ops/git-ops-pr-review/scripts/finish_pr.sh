#!/bin/bash
# Posts the review of a pull request, then merges it or leaves it unmerged.
# Usage: bash finish_pr.sh [--repo owner/repo] [--method merge|squash|rebase] [--comments comments.json] [--check] <number> <reviewed commit> <approve|reject> <review.md>
#   approve  posts the review as an approval, then merges; --method defaults to squash
#   reject   posts the review as a request for changes; nothing is merged
#   --comments  adds inline comments from a JSON list of {path, line, body, side?}; side defaults to RIGHT, the new file
#   --check  only reports whether the action is possible; nothing on GitHub changes
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/../../scripts/github.sh"
. "$(cd "$(dirname "$0")" && pwd)/pr_state.sh"

REPOSITORY=""
METHOD="squash"
COMMENTS_FILE=""
CHECK_ONLY=false
while [ $# -gt 0 ]; do
    case "$1" in
        --repo) [ $# -ge 2 ] || fail "--repo needs owner/repo"; REPOSITORY="$2"; shift 2 ;;
        --method) [ $# -ge 2 ] || fail "--method needs merge, squash or rebase"; METHOD="$2"; shift 2 ;;
        --comments) [ $# -ge 2 ] || fail "--comments needs a JSON file"; COMMENTS_FILE="$2"; shift 2 ;;
        --check) CHECK_ONLY=true; shift ;;
        --*) fail "unknown option: $1" ;;
        *) break ;;
    esac
done
[ $# -eq 4 ] || fail "usage: finish_pr.sh [--repo owner/repo] [--method merge|squash|rebase] [--comments comments.json] [--check] <number> <reviewed commit> <approve|reject> <review.md>"
NUMBER="$1"
REVIEWED="$2"
DECISION="$3"
BODY="$4"
printf '%s' "$REVIEWED" | grep -Eq '^[0-9a-f]{40}$' || fail "give the full 40-character commit that was reviewed"
case "$DECISION" in approve|reject) ;; *) fail "the decision must be approve or reject" ;; esac
case "$METHOD" in merge|squash|rebase) ;; *) fail "the method must be merge, squash or rebase" ;; esac
[ -s "$BODY" ] || fail "the review text is missing or empty: $BODY"

load_github_settings
COMMENTS="[]"
if [ -n "$COMMENTS_FILE" ]; then
    # A malformed list must stop here, before anything is posted.
    COMMENTS="$(jq -ce 'if type == "array" and length > 0 and all(.[];
        (.path | type == "string" and length > 0) and (.line | type == "number" and . >= 1)
        and (.body | type == "string" and length > 0) and ((.side // "RIGHT") | IN("LEFT", "RIGHT")))
        then map({path, line, body, side: (.side // "RIGHT")}) else error("bad list") end' "$COMMENTS_FILE" 2>/dev/null)" \
        || fail "the inline comments must be a JSON list of {path, line, body, side?}: $COMMENTS_FILE"
fi
resolve_repository "$REPOSITORY"

# Stops when the pull request is not the one that was reviewed, or cannot be merged cleanly.
check_state() {
    load_pull_request "$NUMBER"
    [ "$(pull .state)" = "open" ] || fail "pull request #$NUMBER is not open"
    [ "$(pull .head.sha)" = "$REVIEWED" ] || fail "new commits arrived after the review (now $(pull .head.sha)). Review them first"
    [ "$DECISION" = "approve" ] || return 0
    [ "$(pull .draft)" = "false" ] || fail "pull request #$NUMBER is still a draft"
    [ "$(pull .mergeable)" = "true" ] || fail "it cannot be merged: conflicts, or GitHub has not worked it out yet"
    load_checks
    [ -z "$CHECKS_FAILED" ] || fail "checks failed: $CHECKS_FAILED"
    [ -z "$CHECKS_PENDING" ] || fail "checks are still running: $CHECKS_PENDING"
}
check_state
if [ "$CHECK_ONLY" = true ]; then
    echo "ready to $DECISION: #$NUMBER at $REVIEWED"
    exit 0
fi

# GitHub does not let authors approve or reject their own pull request, so theirs gets a plain comment.
github_api GET "https://api.github.com/user"
[ "$HTTP_CODE" = "200" ] || fail_response "the token's account could not be read"
if [ "$(printf '%s' "$RESPONSE" | jq -r .login)" = "$(pull .user.login)" ]; then EVENT="COMMENT"
elif [ "$DECISION" = "approve" ]; then EVENT="APPROVE"
else EVENT="REQUEST_CHANGES"; fi
github_api POST "$API/pulls/$NUMBER/reviews" -d "$(jq -n --arg sha "$REVIEWED" --arg event "$EVENT" --rawfile body "$BODY" \
    --argjson comments "$COMMENTS" '{commit_id: $sha, event: $event, body: $body, comments: $comments}')"
[ "$HTTP_CODE" = "200" ] || fail_response "the review was not posted, and nothing was merged"
echo "review posted ($EVENT): $(printf '%s' "$RESPONSE" | jq -r .html_url)"
if [ "$DECISION" = "reject" ]; then
    echo "not merged: #$NUMBER stays open for changes"
    exit 0
fi

# GitHub merges only if the newest commit is still the reviewed one.
check_state
github_api PUT "$API/pulls/$NUMBER/merge" -d "$(jq -n --arg sha "$REVIEWED" --arg method "$METHOD" '{sha: $sha, merge_method: $method}')"
[ "$HTTP_CODE" = "200" ] || fail_response "the review is posted, but the merge failed"
echo "merged: $(printf '%s' "$RESPONSE" | jq -r .sha)"
