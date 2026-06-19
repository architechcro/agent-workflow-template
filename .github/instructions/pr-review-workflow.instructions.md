---
description: "PR review workflow configuration and rules — applied to all TypeScript files"
applyTo: "**/*.{ts,tsx}"
---

# PR Review Workflow

## Configuration

```yaml
jira_project_key: "{{PROJECT_KEY}}"
jira_mcp_prefix: "{{MCP_ATLASSIAN_PREFIX}}"
jira_bug_labels: ["pr-review", "copilot-review", "auto-generated"]
review_timeout_seconds: 600
review_poll_interval: 30
reflection_enabled: true
reflection_threshold: 3
parent_epic_detection: auto
```

## Trigger Rules

1. **Automatic**: GitHub Action requests Copilot review on every non-draft PR push
2. **Manual**: Invoke `@{{AGENT_PREFIX}}-pr-reviewer` in Copilot Chat
3. **PM Integration**: PM agent triggers after PR creation (Phase 4d)

## Bug Filing Rules

- Parent Epic: auto-detected from branch `feature/{{PROJECT_KEY}}-xxx-*`
- Labels: `pr-review`, `copilot-review`, `auto-generated`
- Summary format: `[PR Review] <issue> in <filename>`
- Linked to parent Epic/Story

## Review Cycle Quality Gate

Before marking cycle complete:
- [ ] All Jira bugs transitioned to Done
- [ ] All PR threads resolved (or justified skip)
- [ ] `lint` passes
- [ ] `typecheck` passes
- [ ] `test` passes (scoped to affected packages)
- [ ] No new review comments from the fix push
- [ ] Reflection log created (if threshold met)

## Self-Reflection Rules

- Only triggers when `issues_found >= reflection_threshold`
- Changes to instructions are minimal and surgical
- New rules are attributed with PR number and date
- Never introduces contradictions with existing rules
- Instruction files have max size limits (see reflector agent)

## Thread Resolution Rules

- Only resolve threads where fix directly addresses the comment
- Reply with commit SHA and Jira bug key
- Never resolve threads that weren't fixed
- Outdated threads can be resolved with explanatory note
