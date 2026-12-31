---
name: git-ops-new-repo
description: Generate repository metadata and handle the first push to a new GitHub repository. Internal sub-skill of git-ops.
---

# New GitHub Repository

1. **Prepare the name and description.** Inspect the eligible project files to identify what the project does. Keep any name or description the user supplied and generate any missing field. Use a short, descriptive, lowercase hyphenated name and a one-sentence description grounded in the project. Leave confidential details and local paths out of the metadata. Present both fields even when authentication is unavailable. A request for metadata alone ends with the draft.
2. **Check the local branch and destination.** Use the requested GitHub owner and visibility when specified. Otherwise use the authenticated account and default to private. Inspect existing remotes so the new repository does not replace an existing destination. If the intended working tree changes need a commit, use `git-commit` within the requested scope. Apply the shared exclusions and sensitive data gate to the history the selected branch would publish.
3. **Create or configure the remote.** Use the chosen name and set the description when creating the repository. For example, on an authenticated machine with an unused `origin`, run `gh repo create <name> --private --description "<description>" --source=. --remote=origin`. When the user has already created the repository, use the supplied URL for the authorized remote setup. If authentication is required for the requested step, ask the user to sign in.
4. **Push only with explicit authorization.** A request to push to a new repository includes creating the destination. A remote URL or confirmation that the repository is ready completes the setup step. Push the selected branch and set its upstream only under the shared push authorization rules. If creation succeeds and an authorized push fails, resume from the created remote.
5. **Verify and report.** Check the GitHub name, description, and visibility. If the branch was pushed, compare its remote tip to the local commit. Report the repository URL and the steps completed.
