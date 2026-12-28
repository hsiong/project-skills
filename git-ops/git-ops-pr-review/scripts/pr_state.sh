# Shared pull request state for the review scripts. Source it after github.sh; do not run it.

# load_pull_request <number>: sets API and PULL. GitHub works out mergeability in the background, so wait for it.
load_pull_request() {
    local try
    printf '%s' "$1" | grep -Eq '^[1-9][0-9]*$' || fail "the pull request number must be a number: $1"
    API="https://api.github.com/repos/$REPO"
    for try in 1 2 3 4 5 6; do
        github_api GET "$API/pulls/$1"
        [ "$HTTP_CODE" = "200" ] || fail_response "pull request #$1 could not be read"
        PULL="$RESPONSE"
        [ "$(pull .state)" = "open" ] && [ "$(pull .mergeable)" = "null" ] || return 0
        sleep "${PR_POLL_SECONDS:-2}"
    done
}

pull() {
    printf '%s' "$PULL" | jq -r "$1"
}

# load_checks: sets CHECKS_FAILED, CHECKS_PENDING, and CHECKS_TEXT for the newest commit.
load_checks() {
    local sha runs statuses
    sha="$(pull .head.sha)"
    github_api GET "$API/commits/$sha/check-runs?per_page=100"
    [ "$HTTP_CODE" = "200" ] || fail_response "checks could not be read"
    runs="$RESPONSE"
    [ "$(printf '%s' "$runs" | jq .total_count)" -le 100 ] || fail "more than 100 checks; look at them on GitHub"
    github_api GET "$API/commits/$sha/status"
    [ "$HTTP_CODE" = "200" ] || fail_response "commit status could not be read"
    statuses="$RESPONSE"
    CHECKS_FAILED="$(jq -rn --argjson r "$runs" --argjson s "$statuses" '[($r.check_runs[] | select(.status == "completed" and ([.conclusion] | inside(["success", "neutral", "skipped"]) | not)) | .name), ($s.statuses[] | select(.state == "failure" or .state == "error") | .context)] | join(", ")')"
    CHECKS_PENDING="$(jq -rn --argjson r "$runs" --argjson s "$statuses" '[($r.check_runs[] | select(.status != "completed") | .name), ($s.statuses[] | select(.state == "pending") | .context)] | join(", ")')"
    if [ -n "$CHECKS_FAILED" ]; then CHECKS_TEXT="failed: $CHECKS_FAILED"
    elif [ -n "$CHECKS_PENDING" ]; then CHECKS_TEXT="still running: $CHECKS_PENDING"
    elif [ "$(jq -n --argjson r "$runs" --argjson s "$statuses" '$r.total_count + ($s.statuses | length)')" -eq 0 ]; then CHECKS_TEXT="none set up"
    else CHECKS_TEXT="all passed"; fi
}
