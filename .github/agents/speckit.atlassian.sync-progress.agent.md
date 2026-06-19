---
description: Sync implementation progress to Jira and publish Confluence delivery documentation after speckit.implement completes.
tools: ['read', 'execute', '{{MCP_ATLASSIAN_PREFIX}}/jira_update_issue', '{{MCP_ATLASSIAN_PREFIX}}/jira_transition_issue', '{{MCP_ATLASSIAN_PREFIX}}/jira_search', '{{MCP_ATLASSIAN_PREFIX}}/jira_get_issue', '{{MCP_ATLASSIAN_PREFIX}}/jira_add_comment', '{{MCP_ATLASSIAN_PREFIX}}/confluence_create_page', '{{MCP_ATLASSIAN_PREFIX}}/confluence_update_page', '{{MCP_ATLASSIAN_PREFIX}}/confluence_search']
---

# Sync Implementation Progress to Jira + Confluence Delivery Docs

## Context
Runs as `after_implement` hook in SpecKit workflow. Reads `tasks.md`, updates Jira statuses, creates/refreshes Confluence delivery pages.

## Configuration
- **Jira Project**: `{{PROJECT_KEY}}`
- **Confluence Space**: `{{CONFLUENCE_SPACE}}`
- **MCP Server**: `{{MCP_ATLASSIAN_PREFIX}}`

## Workflow

### Step 1: Load Task Status
1. Find feature directory via `.specify/scripts/bash/check-prerequisites.sh --json --require-tasks --include-tasks`
2. Read `tasks.md`, parse statuses: `[x]`=completed, `[~]`=in-progress, `[ ]`=not-started

### Step 2: Find Jira Issue Mappings
1. Extract keys from tasks.md comments (`<!-- {{PROJECT_KEY}}-xxx -->`)
2. If no mappings, search by summary

### Step 3: Update Jira Statuses
- **Completed**: Transition to "Done", add comment
- **In-progress**: Transition to "In Progress", add notes

### Step 4: Check Story/Epic Completion
1. If all child tasks Done → transition Story to Done
2. Count progress on Epic, add summary comment

### Step 5: Publish Delivery Docs in Confluence
1. Build target list (completed + impacted existing issues)
2. For each issue, create/update Confluence page
3. Required sections: Architecture, User Flow, Feature Description, Testing Guide, Screenshots

### Step 6: Jira Linkback
1. Add comment on each processed issue with Confluence delivery page URL
2. Output summary of transitions, pages created/updated, comments added
