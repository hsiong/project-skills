---
name: git-ops-release
description: Publish a GitHub release for a version tag, with release notes and downloadable files. Internal sub-skill of git-ops.
---

# Release

Publish a version on GitHub so that others can read what changed and download the files.

## Workflow

1. **Check the version**:
   - Take the version from the request or the project's manifest. If they disagree, or neither has one, ask.
   - List existing tags and releases. Never replace or move a published tag or release; use a new version instead.
2. **Check the state**:
   - Check that the release commit exists on GitHub before publishing. If the commit is available only locally, continue with local preparations and apply the shared push authorization rules before any transfer. If related changes are still uncommitted, stop and ask.
   - Settle any planned history rewrite first, because a tag keeps pointing to the old commit.
3. **Build the files** (only when the project ships some):
   - Use the project's own release script and build from the exact commit to be tagged.
   - Run the project's checks and open or verify the built file. Report what was not tested, such as another processor type.
   - Provide a SHA-256 checksum for each download.
   - State honestly how the files are signed. A self-signed certificate is not a verified publisher.
4. **Write the notes** in the repository's main language:
   - Highlights, how to install, known limits, and changes since the previous release (`git log <previous_tag>..HEAD --oneline`).
   - Leave out unverified claims, local paths, and personal details.
5. **Tag**. Reuse a tag that already points to the release commit on GitHub. Otherwise create a local annotated tag with `git tag -a <tag> -m "Release <tag>"`. Push only that tag if the user explicitly authorizes it. If the tag is still local, report that publishing is waiting on the remote tag.
6. **Publish** from the user's project:

   ```bash
   bash git-ops-release/scripts/create_release.sh [--repo owner/repo] [--draft] [--prerelease] \
     <tag> <title> <notes.md> [file]...
   ```

   The release stays a draft until every file is uploaded.
7. **Verify**: open the public release without the token, download each file, and compare its checksum.

## Strict Constraints

- Publish only when the user asked for a release; otherwise use `--draft`.
- If publishing fails halfway, report the draft's address and what is missing. Do not delete anything without asking.
- Certificates, private keys, and passwords never go into the repository, the release files, or the notes.

## Output Requirements

- Release address, version, file names with checksums, and anything not verified.
