# Project Skills (`codex-skills`)

<p align="center">
  <strong>Curated, production-grade AI agent skills for OpenAI Codex, Gemini CLI, Claude CLI, and Antigravity.</strong><br>
  Equip coding assistants with zero-branch Git automation, strict multi-language engineering standards, and high-impact developer tooling.
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache%202.0-blue.svg" alt="License: Apache 2.0"></a>
  <img src="https://img.shields.io/badge/Skills-10%20Production%20Ready-success.svg" alt="Skills: 10 Production Ready">
  <img src="https://img.shields.io/badge/Runtimes-Codex%20%7C%20Gemini%20CLI%20%7C%20Claude%20CLI%20%7C%20Antigravity-blueviolet.svg" alt="Runtimes: Codex | Gemini CLI | Claude CLI | Antigravity">
  <img src="https://img.shields.io/badge/Standard-Agents%20Skill%20Spec-informational.svg" alt="Agents Skill Spec">
</p>

<p align="center">
  English | <a href="docs/zh-CN/README-cn.md">简体中文</a>
</p>

---

## ⚡ Overview

**Project Skills** is a battle-tested repository of specialized skills designed for AI coding agents (OpenAI Codex, Gemini CLI, Claude CLI, Antigravity, and other skill-aware autonomous coding environments). 

Instead of letting AI assistants make loose assumptions, invent uncontrolled git branches, or pollute codebases with oversized diffs, this collection enforces:

- 🛡️ **Hard Safety & Boundary Guardrails**: Proactive scans for hardcoded secrets, `TODO` markers, and sensitive configuration files prior to staging or committing.
- 🚀 **Zero-Pollution Git Workflows**: Direct remote issue pushes (`HEAD:fix/<issue_code>`) without local branch clutter, plus automated conventional commit splitting.
- 📐 **Rigorous Engineering Standards**: Production-tested architectural conventions for Java (Spring Boot / OpenFeign), Python, and React that enforce minimal necessary diffs and clean layering.
- 🛠️ **Developer Productivity Tooling**: Automated bilingual README generation, session-to-daily-report compilation, and headless HTML-to-JPG rendering.

---

## 🧩 Architecture & Workflow

AI agents dynamically discover skills from metadata (`name` and `description`) up front, loading full instructions and scripts only when relevant user intent or explicit commands match.

```mermaid
flowchart TD
    User(["User Prompt / Task"]) --> Router{"Agent Skill Router"}
    
    subgraph Discovery ["Skill Discovery (~/.agents/skills)"]
        Router -->|"Intent Matching"| Meta["Scan YAML Frontmatter (name, description)"]
        Meta -->|"Activate on Relevance"| LoadedSkill["Load Full SKILL.md Instructions"]
    end

    subgraph Execution ["Disciplined Execution"]
        LoadedSkill --> SafetyGate{"Safety Gates & Boundary Checks"}
        SafetyGate -->|"Secret / TODO Detected"| Abort["Abort & Report File + Line"]
        SafetyGate -->|"Passed"| Action{"Execute Specialized Task"}
        
        Action --> GitFlow["Git / Issue Operations\n(Atomic Commits, Remote Direct Push)"]
        Action --> CodeGen["Code Generation\n(Minimal Diff, Architecture Conventions)"]
        Action --> Tools["Developer Tools\n(Playwright Capture, Daily Reports)"]
    end

    GitFlow --> Result(["Clean, Verified Delivery"])
    CodeGen --> Result
    Tools --> Result
```

---

## 📦 Skill Catalog

The repository currently includes **10 production-ready skills** across three core domains:

### 1. Git & Version Control Automation

| Skill | Primary Triggers | Description & Core Value | Key Guardrails & Boundaries |
| :--- | :--- | :--- | :--- |
| [`git-commit`](git-commit/SKILL.md) | `commit`, `提交`, `milestone`, `milestone tag`, `中文 commit`, `English commit` | Safely groups and generates conventional commits with interactive language selection (English default, Chinese, or custom), plus milestone Git tagging and release notes. | Keeps commits and milestone tags local. Blocks on `TODO` and leaked secrets, ignores untracked files, and splits by business boundary. |
| [`git-ops`](git-ops/SKILL.md) | `生成 issue`, `issue commit: #25 fix null pointer`, `提 pr`, `这个 pr 可以合并吗`, `发布 release` | Handles GitHub operations through sub-skills: issue drafts and submission, issue-linked remote pushes, pull requests, reviews that end in a merge or a rejection, and releases with downloadable files. | Pushes and publishes only with explicit authorization. The token stays in the git-ignored `git-ops/.env` and never appears in output. Issue pushes leave no local branch. |

### 2. Engineering Standards & Code Styles

| Skill | Primary Triggers | Description & Core Value | Key Guardrails & Boundaries |
| :--- | :--- | :--- | :--- |
| [`code`](code/SKILL.md) | Unified router for engineering styles | Master entry point directing agent to specialized language and framework rules. | Enforces minimal diffs, English comments, and common baseline standards. |
| [`code-backend-common`](code/code-backend-common/SKILL.md) | Invoked implicitly by other coding skills | Shared backend foundations: method simplicity, SQL schema standards, strict modification boundaries. | Forbids unrelated refactoring, wrapper-only overloads, raw `Map` usage, or untracked file additions. |
| [`code-backend-java-style`](code/code-backend-java-style/SKILL.md) | Java backend generation, completion, review | Enforces Spring Boot layering: Controller `@Operation`, unified `Result`, DTO validations, JavaDoc. | Controller only routes; business logic lives in Service; DTOs separated without inner classes; no partial entity updates. |
| [`code-backend-java-feign-style`](code/code-backend-java-feign-style/SKILL.md) | `接一个 Feign 接口`, `补 decoder`, `补 interceptor` | Standardizes declarative HTTP clients using OpenFeign with matched DTOs, decoders, and error handling. | Minimal integration diff; follows existing project Feign conventions without rewriting upstream clients. |
| [`code-backend-python-style`](code/code-backend-python-style/SKILL.md) | Python code creation, refactoring, review | Generates idiomatic Python code with type hints, structured logging, and clean modular boundaries. | Produces minimal necessary changes; avoids unnecessary abstractions and framework bloat. |
| [`code-front-style`](code/code-front-style/SKILL.md) | Frontend pages, HTML/CSS/JavaScript, styling, UI interactions | Shared frontend foundations: visual reference fidelity, styling, accessibility, forms, motion, performance, verification; design guidance and a screenshot tool that walks through a page for new pages, restyling, redesigns, or polish. | Preserves existing layout unless a redesign is requested; avoids unnecessary CSS overrides; forbids unrelated refactoring. |
| [`code-front-react-style`](code/code-front-react-style/SKILL.md) | React components, JSX, hooks, signals | Adds React rules for components, hooks, state, and side effects on top of `code-front-style`. | Must satisfy `code-front-style`; minimal diffs with clear state lifecycles. |

### 3. Developer Tooling & Media Automation

| Skill | Primary Triggers | Description & Core Value | Key Guardrails & Boundaries |
| :--- | :--- | :--- | :--- |
| [`tool`](tool/SKILL.md) | `调用工具-日报`, `调用工具-HTML转JPG`, `调用工具-项目指南`, `调用工具-优化README`, `调用工具-归档prompt`; software vetting also on `推荐个软件`, `用什么工具`, `帮我装`, or any reply that names a new tool; skill sync also on `经验同步到skill` | One tool skill that selects among built-in capabilities based on the request. | Loads capability instructions on demand, preserves token context, and enforces silent on-disk prompt recording; rejects software with unfixed bugs matching the user's scenario. |

`调用工具` activates `tool`; the following request selects the capability. A hyphen, space, or colon may separate them. Two exceptions: software vetting runs automatically before any new software is recommended or installed, and skill sync runs when you ask to carry experience into a skill.

| Built-in capability | Invocation example | Instructions |
| :--- | :--- | :--- |
| Daily report | `调用工具-生成今日日报` | [Chinese reports from conversation history and Git changes](tool/references/daily-report.md) |
| HTML to JPG | `调用工具-HTML转JPG` | [High-quality JPG rendering of local HTML](tool/references/html-to-jpg.md) |
| Project guide | `调用工具-详细说明本项目所有功能和配置` | [Complete features, configuration, and setup from scratch](tool/references/project-guide.md) |
| README optimization | `调用工具-优化README` | [Evidence-led English and Chinese READMEs](tool/references/readme-optimizer.md), opening with a legal notice when a project could be misused |
| Software vetting | `推荐个软件` | [Known-issue and fit checks before recommending or installing software](tool/references/software-recommendation.md) |
| Skill sync | `把以上经验同步到 skill` | [Distills what you said and how the thinking changed into reusable guidance, without project details](tool/references/skill-sync.md) |

---

## 🔬 Proof in Action

### Example 1: Safe Git Commit Splitting (`git-commit`)

```text
User: "commit these changes in English"
Agent:
1. Scanning candidate files for secrets and TODOs... [PASSED]
2. Analyzing git diff across 4 files...
   - src/main/java/com/demo/controller/OrderController.java (+24, -2)
   - src/main/java/com/demo/service/OrderService.java (+45, -5)
   - src/main/resources/application.yml (EXCLUDED by security policy)
   - docs/api.md (+12, -0)
3. Staging and committing in discrete business groups:
   - Commit 1 (feat): feat(order): add batch query endpoint for active orders
   - Commit 2 (docs): docs(api): document batch query request parameters
4. Summary: 2 local commits created.
```

### Example 2: Zero-Local-Branch Issue Delivery (`git-ops`)

```text
User: "Commit the order calculation precision fix for #42 and push it to the issue branch."
Agent:
1. Parsed Issue: #42 ("fix order calculation precision bug")
2. Mapped changed files: src/main/java/com/demo/service/CalculatorService.java
3. Created atomic commit: fix: calculate order precision correctly (#42)
4. Pushed directly to remote:
   git push origin HEAD:fix/42
5. Reset local working state (zero branch clutter):
   git reset --soft HEAD~1
6. Ready! Create Pull Request via:
   <pull-request-creation-url>
```

---

## 🚀 Quick Start

### Step 1: Clone the Repository

Set `REPOSITORY_URL` to your repository's clone URL, then clone to the standard agent skills path:

```bash
# Clone to standard user skills directory
git clone \
  "$REPOSITORY_URL" \
  ~/.agents/skills
```

### Step 2: Configure Runtime Discovery

Skills can be discovered by OpenAI Codex, Gemini CLI, Claude CLI, and Antigravity.

#### For OpenAI Codex
Codex detects skills in `~/.agents/skills` (user-global) and `<repo>/.agents/skills` (workspace-local) automatically.

#### For Gemini CLI
To share skills seamlessly with Gemini CLI:

```bash
# Create symbolic link for Gemini CLI skill discovery
ln -s ~/.agents/skills ~/.gemini/config/skills 
```

#### For Claude CLI (Claude Code)
Claude CLI discovers personal skills from `~/.claude/skills` and project-scoped skills from `.claude/skills`.

To share skills globally with Claude CLI:

```bash
# Create symbolic link for Claude CLI skill discovery
mkdir -p ~/.claude
ln -sfn ~/.agents/skills ~/.claude/skills
```

To configure skills for a specific project with Claude CLI:

```bash
# Link project-level skills for Claude CLI
ln -sfn .agents/skills .claude/skills
```

#### For Repository-Level Installation
To pin specific skills directly inside a project repository:

```bash
mkdir -p your-project/.agents/skills
cp -r ~/.agents/skills/git-commit your-project/.agents/skills/
```

### Step 3: Install Helper Script Dependencies (Optional)

The HTML-to-JPG and README capture capabilities of `tool` share its root dependency file; daily reports and project guides do not need these dependencies.

```bash
# Activate the project virtual environment first
python -m pip install \
  -r ~/.agents/skills/tool/requirements.txt
python -m playwright install \
  chromium
```

---

## 🛡️ Safety & Boundary Principles

All skills in this repository follow strict operational constraints to prevent accidents in production codebases:

```
[Incoming Request]
       │
       ▼
┌────────────────────────────────────────────────────────┐
│ 1. Secret & Credential Inspection                     │
│    Blocks: Tokens, Private Keys, Passwords, Cookies    │
├────────────────────────────────────────────────────────┤
│ 2. Code Quality Check                                  │
│    Blocks: Candidate code containing TODO/FIXME        │
├────────────────────────────────────────────────────────┤
│ 3. Path & Configuration Exclusion                      │
│    Ignores: application-*.yml, .env.*, .idea/, .git/   │
├────────────────────────────────────────────────────────┤
│ 4. Git Workspace Protection                            │
│    Never runs blanket `git add .` or untracked stages   │
└────────────────────────────────────────────────────────┘
```

1. **Secret Scanning**: Any candidate file containing real tokens, cloud credentials, database connection strings, or private keys causes an immediate abort.
2. **TODO Enforcement**: Unfinished items marked with `TODO` cannot be committed silently; the agent halts and reports file and line numbers.
3. **Protected Files**: Configuration files matching `*/application-*.yml`, `config/.env.*`, `*/.idea/*`, and files listed in `.gitignore` are strictly excluded from staging.
4. **Minimal Diff Discipline**: When generating or modifying code, skills prohibit unrelated refactorings, cosmetic reformatting of untouched methods, and redundant abstraction layers.

---

## 🛠️ Developing New Skills

To contribute or add a custom skill to this repository, adhere to the standard Codex Skill specification:

```
my-skill/
├── SKILL.md              # [Required] YAML frontmatter + explicit rules & workflow
├── agents/
│   └── openai.yaml       # [Optional] Metadata and MCP tool declarations
├── scripts/              # [Optional] Executable automation scripts
├── references/           # [Optional] Supporting specs, templates, and conventions
└── requirements.txt      # [Required if Python scripts exist] Synchronized dependencies
```

### Minimal `SKILL.md` Example

```markdown
---
name: my-skill
description: "Handles <specific task> when users say <trigger phrase 1>, <trigger phrase 2>. Do not trigger for <out-of-scope task>."
---

# My Skill

## Scope & Boundaries
- Only touch relevant files.
- Never modify unrelated code.

## Workflow
1. Parse user input.
2. Execute validation.
3. Produce concise output.
```

### Best Practices
- **Explicit Triggers**: Include both natural positive triggers and explicit anti-triggers in `description`.
- **Single Responsibility**: Keep skills focused on one coherent domain.
- **English Default**: Write `SKILL.md` in concise English to maximize multi-LLM comprehension.
- **Synchronized Dependencies**: Every skill containing Python code must maintain a root `requirements.txt`.

---

## 📄 License

This repository is licensed under the **Apache License 2.0**. See the [LICENSE](LICENSE) file for complete details.
