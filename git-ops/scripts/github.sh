# Shared GitHub access for the git-ops scripts. Source it; do not run it.
# Needs bash, curl and jq.

GIT_OPS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

fail() {
    echo "error: $*" >&2
    exit 1
}

# load_env_file <file> <allowed key>...
# Reads only the allowed keys and never replaces a value that is already set.
load_env_file() {
    local env_file="$1" line key val allowed
    shift
    [ -f "$env_file" ] || return 0
    while IFS= read -r line || [ -n "$line" ]; do
        line="${line%$'\r'}"
        if [[ "$line" =~ ^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*)[[:space:]]*=[[:space:]]*(.*)$ ]]; then
            key="${BASH_REMATCH[1]}"
            val="${BASH_REMATCH[2]}"
            val="${val%"${val##*[![:space:]]}"}"
            if [[ "$val" =~ ^\"(.*)\"$ ]] || [[ "$val" =~ ^\'(.*)\'$ ]]; then
                val="${BASH_REMATCH[1]}"
            fi
            for allowed in "$@"; do
                if [ "$key" = "$allowed" ] && [ -z "${!key:-}" ]; then
                    printf -v "$key" '%s' "$val"
                fi
            done
        fi
    done < "$env_file"
}

# The current project's own files come first. The skill's file is shared by all
# projects, so only the token is taken from it, never the repository.
load_github_settings() {
    local env_file
    for env_file in docs/.env .env; do
        load_env_file "$env_file" GITHUB_TOKEN GH_TOKEN GITHUB_REPOSITORY
    done
    load_env_file "$GIT_OPS_DIR/.env" GITHUB_TOKEN GH_TOKEN
    TOKEN="${GITHUB_TOKEN:-${GH_TOKEN:-}}"
    [ -n "$TOKEN" ] || fail "no GitHub token. Set GITHUB_TOKEN, or fill it in $GIT_OPS_DIR/.env"
    command -v jq > /dev/null 2>&1 || fail "jq is required"
}

# resolve_repository [owner/repo]: argument, then GITHUB_REPOSITORY, then the origin remote.
resolve_repository() {
    REPO="${1:-${GITHUB_REPOSITORY:-}}"
    if [ -z "$REPO" ]; then
        REPO="$(git config --get remote.origin.url | sed -E 's#^git@github.com:##; s#^https://github.com/##; s#\.git$##' || true)"
    fi
    printf '%s' "$REPO" | grep -Eq '^[^/[:space:]]+/[^/[:space:]]+$' || fail "repository must be owner/repo"
}

# github_api <method> <url> [curl options]...
# Sets HTTP_CODE and RESPONSE. The token goes through a file descriptor,
# so it does not show up in the process list.
github_api() {
    local method="$1" url="$2" output
    shift 2
    output="$(curl -sS -w '\n%{http_code}' -X "$method" \
        --config <(printf 'header = "Authorization: Bearer %s"\n' "$TOKEN") \
        -H "Accept: application/vnd.github+json" \
        -H "X-GitHub-Api-Version: 2022-11-28" \
        "$@" "$url")" || fail "GitHub could not be reached"
    HTTP_CODE="${output##*$'\n'}"
    RESPONSE="${output%$'\n'*}"
    [ "$HTTP_CODE" != "401" ] || fail "GitHub rejected the token: it is wrong, expired, or revoked"
}

# fail_response <what failed>: reports GitHub's own message.
fail_response() {
    fail "$1 (HTTP $HTTP_CODE): $(printf '%s' "$RESPONSE" | jq -r '.message // .' 2>/dev/null || printf '%s' "$RESPONSE")"
}
