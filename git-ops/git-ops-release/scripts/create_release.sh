#!/bin/bash
# Publishes a GitHub release for a tag that is already on GitHub.
# Usage: bash create_release.sh [--repo owner/repo] [--draft] [--prerelease] <tag> <title> <notes.md> [file]...
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/../../scripts/github.sh"

REPOSITORY=""
KEEP_DRAFT=false
PRERELEASE=false
while [ $# -gt 0 ]; do
    case "$1" in
        --repo) [ $# -ge 2 ] || fail "--repo needs owner/repo"; REPOSITORY="$2"; shift 2 ;;
        --draft) KEEP_DRAFT=true; shift ;;
        --prerelease) PRERELEASE=true; shift ;;
        --*) fail "unknown option: $1" ;;
        *) break ;;
    esac
done
[ $# -ge 3 ] || fail "usage: create_release.sh [--repo owner/repo] [--draft] [--prerelease] <tag> <title> <notes.md> [file]..."
TAG="$1"
TITLE="$2"
NOTES="$3"
shift 3
[ -s "$NOTES" ] || fail "release notes are missing or empty: $NOTES"
for file in "$@"; do [ -s "$file" ] || fail "file is missing or empty: $file"; done

load_github_settings
resolve_repository "$REPOSITORY"
API="https://api.github.com/repos/$REPO"

# Without this check GitHub would create the tag itself, on whatever is newest.
github_api GET "$API/git/ref/tags/$TAG"
[ "$HTTP_CODE" = "200" ] || fail_response "tag $TAG was not found on GitHub"
github_api GET "$API/releases/tags/$TAG"
[ "$HTTP_CODE" = "404" ] || fail "release $TAG already exists or could not be checked (HTTP $HTTP_CODE)"

# It stays a draft until every file has arrived, so nobody sees half a release.
github_api POST "$API/releases" -d "$(jq -n --arg tag "$TAG" --arg title "$TITLE" --rawfile body "$NOTES" \
    --argjson prerelease "$PRERELEASE" '{tag_name: $tag, name: $title, body: $body, draft: true, prerelease: $prerelease}')"
[ "$HTTP_CODE" = "201" ] || fail_response "release not created"
RELEASE_ID="$(printf '%s' "$RESPONSE" | jq -r .id)"
RELEASE_URL="$(printf '%s' "$RESPONSE" | jq -r .html_url)"

for file in "$@"; do
    NAME="$(basename "$file")"
    github_api POST "https://uploads.github.com/repos/$REPO/releases/$RELEASE_ID/assets?name=$(jq -rn --arg name "$NAME" '$name | @uri')" \
        -H "Content-Type: application/octet-stream" --data-binary "@$file"
    [ "$HTTP_CODE" = "201" ] || fail_response "upload failed: $NAME. An unpublished draft is left at $RELEASE_URL"
    echo "uploaded: $NAME"
done

if [ "$KEEP_DRAFT" = false ]; then
    github_api PATCH "$API/releases/$RELEASE_ID" -d '{"draft": false}'
    [ "$HTTP_CODE" = "200" ] || fail_response "files uploaded, but the release is still a draft at $RELEASE_URL"
    RELEASE_URL="$(printf '%s' "$RESPONSE" | jq -r .html_url)"
fi
echo "$([ "$KEEP_DRAFT" = true ] && echo draft || echo published): $RELEASE_URL"
