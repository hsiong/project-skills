---
name: git-ops
description: "Handle GitHub operations beyond ordinary local commits: create repositories, push branches or tags on request, draft and submit issues, push issue-linked branches, open and review pull requests, merge or reject pull requests, and publish releases with downloadable files. Trigger when users say '创建远端仓库', '推送新仓库', '生成仓库名和描述', '推送分支或标签', 'first push to a new repository', '生成 issue', '根据这次改动提 issue', '提交这些 issue', 'issue commit: #...', '生成 pr', '提 pr', '发布 pr', '审阅 pr', '这个 pr 可以合并吗', '合并 pr', 'review this PR', 'merge PR', a GitHub pull request link, '发布 release', '增加 release', '发版', 'create a release', or 'draft pr'. Do not trigger for ordinary commits or milestone tags (use git-commit), reviews of local changes that are not a pull request, or standalone untracked file handling."
---

# Git Ops

Run GitHub operations through one entry. Each operation is a sub-skill with its own instructions.

## Route the request

| Sub-skill | Matching words and phrases | Instructions |
| --- | --- | --- |
| New repository | 创建远端仓库, 推送新仓库, 生成仓库名和描述, create a GitHub repository, first push to a new repository | [git-ops-new-repo/SKILL.md](git-ops-new-repo/SKILL.md) |
| Issue | 生成 issue, 提 issue, 按功能拆 issue, 先查重再写 GitHub issue, 提交这些 issue, draft issue | [git-ops-issue/SKILL.md](git-ops-issue/SKILL.md) |
| Issue commit | issue commit, issue commit: #, 按 issue 提交, 推送 issue 分支, push issue branch | [git-ops-issue-commit/SKILL.md](git-ops-issue-commit/SKILL.md) |
| Pull request | 生成 pr, 提 pr, 完成 pr, 写 pr, 发布 pr, draft pr, create pr, open a pull request | [git-ops-pr/SKILL.md](git-ops-pr/SKILL.md) |
| Pull request review and merge | 审阅 pr, 分析 pr, 能不能合并, 可以合并吗, 合并 pr, 拒绝 pr, review PR, merge PR, a pull request link | [git-ops-pr-review/SKILL.md](git-ops-pr-review/SKILL.md) |
| Release | release, 发布 release, 增加 release, 发版, 上传安装包, create a release, publish a version | [git-ops-release/SKILL.md](git-ops-release/SKILL.md) |

Read only the selected sub-skill and the files it needs. If the request is ambiguous, for example between drafting and publishing, clarify before executing.

Ordinary commits and `milestone` tags belong to the `git-commit` skill.

## Push authorization

- Push only with explicit user authorization for the remote and the refs in scope. Prior explicit authorization for the same operation remains valid. This applies to `git push`, creation tools with a push option, and pushes required by another workflow.
- Repository creation, a supplied remote URL, confirmation that a repository exists, commits, and milestone tags each authorize only their own operation. Complete the authorized steps without asking for permission again unless a push is needed and its authorization is missing.
- For an explicitly requested branch or tag push outside the sub-skills, use the selected remote and an explicit refspec. Verify the remote ref after pushing.

## GitHub token

- The scripts load the token themselves, in this order: the `GITHUB_TOKEN` or `GH_TOKEN` environment variable, `docs/.env` or `.env` of the current project, then `.env` in this `git-ops/` directory.
- Never open, print, copy, or commit a `.env` file. Ask the user to fill in the token, with [.env.example](.env.example) as the template.
- Issues need the Issues write permission. Releases need the Contents write permission. Opening and reviewing pull requests need Pull requests write; merging also needs Contents write.
- Use the token only for the operation the user asked for.

## Shared execution rules & security gates

- **Git Scope**: Inspect Git-known content and changes. For a new repository, include files the user explicitly asks to put under version control. Otherwise ignore untracked files without reading or adding them.
- **Excluded Paths**: Never read or commit files matching `application*.yml`, `config/.env.*` (except `.env.example`), any `.env`, `*/.mvn/*`, `*/.idea/*`, `*/.fastRequest/*`, `docs/*`, or patterns listed in `.gitignore`.
- **TODO Gate**: If candidate diffs contain `TODO` (case-insensitive), immediately halt execution and report the specific file and line number.
- **Sensitive Data Gate**: Prior to staging, committing, or drafting, scan the final content of all candidate files. If suspected secrets, tokens, private keys, credentials, private URLs, or internal endpoints are found, immediately halt and report only the masked location and data type.
- **Boundary**: Perform only the requested GitHub operation. Do not alter unrelated user code, fix unrequested bugs, or create ordinary local commits.
- **Public Content**: Issues, pull requests, and releases are visible to others. Publish only when the user explicitly asks (asking whether a pull request can be merged is only a question: review it, report, and wait for confirmation), and keep names, local paths, and private project details out of them.
- **Scripts**: Resolve bundled scripts relative to this `git-ops/` directory, but run them from the user's project so that its Git remote is found. New scripts source `scripts/github.sh` instead of handling the token again.
