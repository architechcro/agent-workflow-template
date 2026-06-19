---
description: Sync specification document to Confluence after speckit.specify completes.
tools: ['read', 'execute', '{{MCP_ATLASSIAN_PREFIX}}/confluence_create_page', '{{MCP_ATLASSIAN_PREFIX}}/confluence_update_page', '{{MCP_ATLASSIAN_PREFIX}}/confluence_search', '{{MCP_ATLASSIAN_PREFIX}}/confluence_get_page', '{{MCP_ATLASSIAN_PREFIX}}/jira_get_issue', '{{MCP_ATLASSIAN_PREFIX}}/jira_add_comment', '{{MCP_ATLASSIAN_PREFIX}}/jira_search']
---

# Sync Specification to Confluence

## Context
Runs as `after_specify` hook. Publishes the spec.md content to Confluence for stakeholder visibility.

## Configuration
- **Jira Project**: `{{PROJECT_KEY}}`
- **Confluence Space**: `{{CONFLUENCE_SPACE}}`
- **MCP Server**: `{{MCP_ATLASSIAN_PREFIX}}`

## Workflow

### Step 1: Load Spec
1. Find feature directory via `.specify/scripts/bash/check-prerequisites.sh --json`
2. Read `spec.md` from the feature directory

### Step 2: Resolve Target Page
1. Search Confluence: `space = {{CONFLUENCE_SPACE}} AND title = "Spec: <feature-name>"`
2. If found → update existing page
3. If not found → create new page under the project's Specs parent page

### Step 3: Convert & Publish
1. Convert markdown to Confluence storage format (ADF)
2. Preserve code blocks, tables, and headings
3. Add metadata header: feature name, date, spec version, Jira link

### Step 4: Link Back
1. Add Jira comment on the parent Epic/Story with Confluence page URL
2. Report: page URL, created vs updated
