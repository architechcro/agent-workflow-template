---
description: Sync task breakdown to Jira after speckit.tasks completes — creates sub-tasks and links to parent stories.
tools: ['read', 'execute', '{{MCP_ATLASSIAN_PREFIX}}/jira_create_issue', '{{MCP_ATLASSIAN_PREFIX}}/jira_search', '{{MCP_ATLASSIAN_PREFIX}}/jira_get_issue', '{{MCP_ATLASSIAN_PREFIX}}/jira_add_comment', '{{MCP_ATLASSIAN_PREFIX}}/jira_update_issue', '{{MCP_ATLASSIAN_PREFIX}}/jira_link_to_epic']
---

# Sync Tasks to Jira

## Context
Runs as `after_tasks` hook. Reads `tasks.md` and creates corresponding Jira sub-tasks linked to parent stories.

## Configuration
- **Jira Project**: `{{PROJECT_KEY}}`
- **MCP Server**: `{{MCP_ATLASSIAN_PREFIX}}`

## Workflow

### Step 1: Load Tasks
1. Find feature directory via `.specify/scripts/bash/check-prerequisites.sh --json --require-tasks --include-tasks`
2. Read `tasks.md`, parse into structured task list

### Step 2: Find Parent Story
1. Look for Jira key in feature directory name or spec metadata
2. Search for the parent Story or Epic

### Step 3: Create Sub-Tasks
For each task in tasks.md:
1. Check if already exists (search by summary under parent)
2. If not exists → create as Sub-task linked to parent
3. Add mapping comment back to tasks.md

### Step 4: Report
1. Add comment on parent Story with sync summary
2. Output: tasks created, tasks skipped, parent key
