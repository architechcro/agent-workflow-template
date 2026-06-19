---
description: Sync implementation plan to Confluence after speckit.plan completes.
tools: ['read', 'execute', '{{MCP_ATLASSIAN_PREFIX}}/confluence_create_page', '{{MCP_ATLASSIAN_PREFIX}}/confluence_update_page', '{{MCP_ATLASSIAN_PREFIX}}/confluence_search', '{{MCP_ATLASSIAN_PREFIX}}/jira_get_issue', '{{MCP_ATLASSIAN_PREFIX}}/jira_add_comment']
---

# Sync Plan to Confluence

## Context
Runs as `after_plan` hook. Publishes plan.md to Confluence for stakeholder review.

## Configuration
- **Jira Project**: `{{PROJECT_KEY}}`
- **Confluence Space**: `{{CONFLUENCE_SPACE}}`
- **MCP Server**: `{{MCP_ATLASSIAN_PREFIX}}`

## Workflow

### Step 1: Load Plan
1. Find feature directory
2. Read `plan.md` from the feature directory

### Step 2: Resolve Target Page
1. Search: `space = {{CONFLUENCE_SPACE}} AND title = "Plan: <feature-name>"`
2. Update if exists, create if not

### Step 3: Convert & Publish
1. Convert markdown to Confluence storage format
2. Include: phases, milestones, dependencies, risks

### Step 4: Link Back
1. Add Jira comment on parent Epic with plan page URL
2. Report: page URL, created vs updated
