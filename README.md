# Agent Workflow Template

> A portable, self-contained package for automated PR review cycles, Jira-integrated bug tracking, and self-improving agent instructions. Drop into any project in 5 minutes.

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

## Overview

This template gives your project a **multi-agent development workflow** where AI agents:

1. **Coordinate sprints** — PM agent picks up tickets, dispatches to specialists
2. **Review PRs automatically** — GitHub Copilot reviews, issues become tracked Jira bugs
3. **Fix issues autonomously** — Agents resolve review comments and push fixes
4. **Self-improve** — Reflector agent analyzes patterns and updates instructions

```
Push to PR
  │
  ├─→ GitHub Action requests Copilot review (automatic)
  │
  ├─→ @pr-reviewer monitors → extracts issues → files Jira bugs
  │
  ├─→ Fixes all issues → pushes → resolves threads → closes bugs
  │
  └─→ @reflector analyzes patterns → updates instructions/skills
       │
       └─→ Returns to @pm → next ticket
```

## What's Included

```
├── adopt.sh                           # Smart installer (run this)
├── manifest.json                      # Package inventory
│
├── .github/
│   ├── agents/
│   │   ├── pm.agent.md                # Sprint/backlog coordinator
│   │   ├── builder.agent.md           # Implementation orchestrator
│   │   ├── engineer.agent.md          # Code specialist
│   │   ├── architect.agent.md         # Architecture specialist
│   │   ├── designer.agent.md          # Design specialist
│   │   ├── security.agent.md          # Security specialist
│   │   ├── tester.agent.md            # Testing specialist
│   │   ├── pr-reviewer.agent.md       # PR review cycle orchestrator
│   │   ├── reflector.agent.md         # Self-reflection & instruction improver
│   │   └── speckit.atlassian.sync-*.agent.md  # Jira/Confluence sync hooks
│   │
│   ├── instructions/
│   │   ├── pr-review-workflow.instructions.md
│   │   └── dev-practices.instructions.md
│   │
│   ├── prompts/                       # SpecKit workflow prompts
│   ├── workflows/copilot-review.yml   # Auto-request Copilot review
│   ├── hooks/post-push.sh             # Post-push hook
│   └── reflections/                   # Self-reflection history
│
└── scripts/
    ├── pr-review-monitor.sh           # Poll for review completion
    ├── pr-review-extract.sh           # Extract unresolved threads (GraphQL)
    └── pr-review-resolve.sh           # Resolve threads via GraphQL
```

## Quick Start

### 1. Clone this template

```bash
git clone https://github.com/architechcro/agent-workflow-template.git
cd agent-workflow-template
```

### 2. Run the installer in your project

```bash
/path/to/agent-workflow-template/adopt.sh --target /path/to/your-project
```

The script interactively asks for:
- **Project name** — human-readable (e.g., "My App")
- **Jira project key** — e.g., `PROJ`
- **Confluence space key** — e.g., `PS`
- **Atlassian MCP prefix** — e.g., `mcp-atlassian-dev`
- **GitHub MCP prefix** — e.g., `github-mcp`
- **Agent prefix** — e.g., `myapp` (becomes `@myapp-pm`, `@myapp-builder`, etc.)
- **Instance URL** — e.g., `https://yourteam.atlassian.net`

### 3. Non-interactive mode

Create an `adopt.env` file:

```bash
PROJECT_NAME=My App
PROJECT_KEY=PROJ
CONFLUENCE_SPACE=PS
MCP_ATLASSIAN_PREFIX=mcp-atlassian-dev
MCP_GITHUB_PREFIX=github-mcp
AGENT_PREFIX=myapp
INSTANCE_URL=https://yourteam.atlassian.net
```

Then run:

```bash
./adopt.sh --config adopt.env --target /path/to/project
```

### 4. Start using

In VS Code Copilot Chat:

```
@myapp-pm run the sprint backlog
@myapp-pr-reviewer review PR #42
@myapp-reflector reflect on the last review cycle
```

## How It Works

### The Review-Fix-Reflect Loop

```mermaid
sequenceDiagram
    participant Dev as Developer
    participant GH as GitHub Action
    participant CP as Copilot Review
    participant PR as PR Reviewer Agent
    participant Jira as Jira
    participant Eng as Engineer Agent
    participant Ref as Reflector Agent

    Dev->>GH: Push to PR
    GH->>CP: Request review
    CP->>PR: Review complete (threads)
    PR->>PR: Extract issues
    PR->>Jira: File bugs
    PR->>Eng: Dispatch fixes
    Eng->>PR: Fixes applied
    PR->>GH: Push + resolve threads
    PR->>Jira: Close bugs
    PR->>Ref: Hand off summary
    Ref->>Ref: Analyze patterns
    Ref-->>Dev: Updated instructions
```

### Self-Healing Instructions

The Reflector agent applies a **5-Gate Test** before modifying any instruction:

1. Would this rule have prevented the issue? → must be YES
2. Is it specific enough for unambiguous agent execution? → must be YES
3. Does it conflict with existing instructions? → must be NO
4. Is there a simpler enforcement (lint, test, type)? → prefer that
5. Will it remain useful for 10+ PRs? → must be YES

This prevents instruction bloat while ensuring genuine improvements accumulate.

### Agent Hierarchy

```
@pm (coordinator)
 ├── @builder (ticket orchestrator)
 │    ├── @architect (design decisions)
 │    ├── @designer (UI/UX)
 │    ├── @engineer (code)
 │    ├── @tester (verification)
 │    └── @security (review)
 ├── @pr-reviewer (post-push cycle)
 │    ├── @engineer (fixes)
 │    ├── @tester (test fixes)
 │    └── @security (security fixes)
 └── @reflector (self-improvement)
```

## Token System

All template files use replaceable tokens:

| Token | Example | Purpose |
|-------|---------|--------|
| `{{PROJECT_NAME}}` | My App | Human-readable name |
| `{{PROJECT_KEY}}` | PROJ | Jira project key |
| `{{CONFLUENCE_SPACE}}` | PS | Confluence space key |
| `{{MCP_ATLASSIAN_PREFIX}}` | mcp-atlassian-dev | Atlassian MCP tool prefix |
| `{{MCP_GITHUB_PREFIX}}` | github-mcp | GitHub MCP tool prefix |
| `{{AGENT_PREFIX}}` | myapp | Agent name prefix |
| `{{INSTANCE_URL}}` | https://team.atlassian.net | Atlassian instance |

## Safe Adoption

The installer is **non-destructive by design**:

| Existing File | Behavior |
|---------------|----------|
| `.specify/` directory | Preserved — skips SpecKit init |
| `specs/` directory | Preserved — never touched |
| `.github/agents/` (any existing) | Preserved — only adds new agents |
| `.github/instructions/` (any) | Preserved — adds new, never overwrites |
| `.github/workflows/` (any) | Preserved — adds only if missing |
| `scripts/` (any existing) | Preserved — only adds `pr-review-*` |
| Constitution | Preserved — appends review rules if missing |

Use `--dry-run` to preview changes without writing:

```bash
./adopt.sh --dry-run --target /path/to/project
```

## Requirements

- **GitHub CLI** (`gh`) — authenticated
- **Copilot code review** — enabled on the repository
- **Atlassian MCP server** — configured for Jira/Confluence access
- **VS Code** with Copilot Chat in agent mode
- **jq** — for JSON processing in scripts

## Customization

### Fill in specialist agents

After adoption, add your project's patterns to the stub agents:

- `engineer.agent.md` — Framework patterns, folder conventions
- `architect.agent.md` — System design patterns, schema conventions
- `designer.agent.md` — Design system, component library
- `security.agent.md` — Compliance requirements, auth patterns
- `tester.agent.md` — Test conventions, fixture patterns

### Adjust self-reflection sensitivity

In `.github/instructions/pr-review-workflow.instructions.md`:

```yaml
reflection_enabled: true      # Toggle reflection on/off
reflection_threshold: 3       # Min issues before reflection triggers
```

### Multi-repo organizations

1. Keep this template in a shared repo
2. Run `adopt.sh` in each project repo
3. Each repo accumulates its own `.github/reflections/` history
4. Reflector improvements stay local to each repo

## Blog Post

For a detailed explanation of the architecture, review cycle, and self-healing patterns:

📖 [AI-Powered Development Workflows: Building Agent Teams That Review, Fix, and Improve Their Own Code](https://meet.archy-ai.com/blog/ai-powered-development-workflows-agent-teams)

## License

MIT — use freely in personal and commercial projects.
